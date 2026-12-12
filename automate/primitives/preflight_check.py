#!/usr/bin/env python3
"""Static preflight gate blocking hardcoded secrets, missing HTTP timeouts, missing --dry-run, and unpinned images."""

from __future__ import annotations

import argparse
import ast
from dataclasses import asdict, dataclass
import json
from pathlib import Path
import re
import sys
from typing import Iterable

SKIP_DIRS = frozenset({".git", "__pycache__", "node_modules", ".venv", "venv", ".mypy_cache", ".pytest_cache"})

_SECRET_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("aws_access_key", re.compile(r"AKIA" r"[0-9A-Z]{16}")),
    ("github_token", re.compile(r"(?:ghp|gho|ghu|ghs|github_pat)_" r"[A-Za-z0-9_]{20,}")),
    ("slack_token", re.compile(r"xox[baprs]-" r"[A-Za-z0-9-]{10,}")),
    ("sk_api_key", re.compile(r"\bsk-(?:proj-|ant-|live-|test-)?" r"[A-Za-z0-9_-]{20,}\b")),
    ("private_key_pem", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----")),
)

_SENSITIVE_VAR_RE = re.compile(
    r"(?:api_?key|secret|password|passwd|token|private_?key|signing_?secret|webhook_?secret)$",
    re.IGNORECASE,
)
_PLACEHOLDER_PREFIXES = ("test-", "example", "placeholder", "changeme", "dummy", "your_", "<", "${", "op://", "env:")

_HTTP_TIMEOUT_METHODS = frozenset({"get", "post", "put", "patch", "delete", "head", "options", "request"})
_HTTP_TIMEOUT_CLIENTS = frozenset({"requests", "httpx"})

_DOCKER_FROM_RE = re.compile(r"^\s*FROM\s+(?:--platform=\S+\s+)?([^\s#]+)(?:\s+AS\s+(\S+))?", re.IGNORECASE)
_YAML_IMAGE_RE = re.compile(r"""^\s*(?:-\s*)?image:\s*["']?([^\s"'#]+)["']?""")
_CURL_RE = re.compile(r"(?:^|[;&|(\s])curl\s+([^\n|;&)]+)")
_DOCKER_RUN_LATEST_RE = re.compile(r"\bdocker\s+(?:run|pull)\b[^\n#]*\s([^\s\"']+:latest)\b")


@dataclass(frozen=True)
class Finding:
    rule: str
    path: str
    line: int
    message: str


def _is_placeholder(val: str) -> bool:
    low = val.strip().lower()
    if not low or len(low) < 8:
        return True
    if low.startswith(_PLACEHOLDER_PREFIXES):
        return True
    if set(low) <= {"x", "*", ".", "-", "_"}:
        return True
    return False


def _is_unpinned_image(image_ref: str) -> str | None:
    ref = image_ref.strip().strip("\"'")
    if not ref or ref.lower() == "scratch":
        return None
    if ref.startswith(("$", "{{", "${{")):
        return None
    if ":latest" in ref or ref.endswith(":latest"):
        return f"Container image uses mutable ':latest' tag: {ref}"
    if "@sha256:" not in ref:
        return f"Container image missing '@sha256:' digest pin: {ref}"
    return None


def _attr_chain(node: ast.AST) -> list[str]:
    parts: list[str] = []
    cur = node
    while isinstance(cur, ast.Attribute):
        parts.append(cur.attr)
        cur = cur.value
    if isinstance(cur, ast.Name):
        parts.append(cur.id)
    return list(reversed(parts))


def _has_non_none_kw(call: ast.Call, name: str) -> bool:
    for kw in call.keywords:
        if kw.arg == name:
            if isinstance(kw.value, ast.Constant) and kw.value.value is None:
                return False
            return True
    return False


def check_python_file(path: Path, text: str) -> list[Finding]:
    findings: list[Finding] = []
    try:
        tree = ast.parse(text, filename=str(path))
    except SyntaxError as exc:
        return [Finding("syntax_error", str(path), exc.lineno or 1, f"Python syntax error: {exc.msg}")]

    defines_cli = False
    has_dry_run_flag = False

    for node in ast.walk(tree):
        if isinstance(node, ast.Constant) and isinstance(node.value, str):
            if "--dry-run" in node.value:
                has_dry_run_flag = True

        if isinstance(node, ast.Assign):
            for target in node.targets:
                if isinstance(target, ast.Name) and _SENSITIVE_VAR_RE.search(target.id):
                    if isinstance(node.value, ast.Constant) and isinstance(node.value.value, str):
                        if not _is_placeholder(node.value.value):
                            findings.append(
                                Finding(
                                    "hardcoded_secret",
                                    str(path),
                                    node.lineno,
                                    f"Hardcoded secret literal assigned to '{target.id}'",
                                )
                            )

        if isinstance(node, ast.Call):
            chain = _attr_chain(node.func)
            joined = ".".join(chain)

            if joined in {"argparse.ArgumentParser", "ArgumentParser", "typer.Typer", "click.command"}:
                defines_cli = True
            if chain and chain[-1] == "command" and "click" in chain:
                defines_cli = True

            if len(chain) == 2 and chain[0] in _HTTP_TIMEOUT_CLIENTS and chain[1] in _HTTP_TIMEOUT_METHODS:
                if not _has_non_none_kw(node, "timeout"):
                    findings.append(
                        Finding(
                            "missing_http_timeout",
                            str(path),
                            node.lineno,
                            f"{joined}() call missing explicit timeout=",
                        )
                    )
            elif joined in {"httpx.Client", "httpx.AsyncClient", "aiohttp.ClientSession"}:
                if not _has_non_none_kw(node, "timeout"):
                    findings.append(
                        Finding(
                            "missing_http_timeout",
                            str(path),
                            node.lineno,
                            f"{joined}() missing explicit timeout=",
                        )
                    )
            elif joined in {"urllib.request.urlopen", "urlopen"}:
                if not _has_non_none_kw(node, "timeout") and len(node.args) < 3:
                    findings.append(
                        Finding(
                            "missing_http_timeout",
                            str(path),
                            node.lineno,
                            f"{joined}() call missing explicit timeout=",
                        )
                    )
            elif joined in {"http.client.HTTPConnection", "http.client.HTTPSConnection", "HTTPConnection", "HTTPSConnection"}:
                if not _has_non_none_kw(node, "timeout") and len(node.args) < 3:
                    findings.append(
                        Finding(
                            "missing_http_timeout",
                            str(path),
                            node.lineno,
                            f"{joined}() missing explicit timeout=",
                        )
                    )

    if defines_cli and not has_dry_run_flag:
        findings.append(
            Finding(
                "missing_dry_run",
                str(path),
                1,
                "CLI automation defines parser/command without '--dry-run' option",
            )
        )
    return findings


def check_text_lines(path: Path, text: str) -> list[Finding]:
    findings: list[Finding] = []
    lines = text.splitlines()
    name_lower = path.name.lower()
    is_dockerfile = name_lower.startswith("dockerfile") or name_lower.endswith(".dockerfile")
    is_yaml = path.suffix.lower() in {".yml", ".yaml"}
    is_shell = path.suffix.lower() == ".sh"
    stages: set[str] = set()

    for idx, line in enumerate(lines, start=1):
        for rule_name, pat in _SECRET_PATTERNS:
            if pat.search(line):
                findings.append(Finding(rule_name, str(path), idx, f"Potential hardcoded secret ({rule_name})"))

        if is_dockerfile or is_shell:
            m_from = _DOCKER_FROM_RE.match(line)
            if m_from:
                img = m_from.group(1)
                alias = m_from.group(2)
                if img not in stages:
                    err = _is_unpinned_image(img)
                    if err:
                        findings.append(Finding("unpinned_container_image", str(path), idx, err))
                if alias:
                    stages.add(alias)

        if is_yaml:
            m_img = _YAML_IMAGE_RE.match(line)
            if m_img:
                err = _is_unpinned_image(m_img.group(1))
                if err:
                    findings.append(Finding("unpinned_container_image", str(path), idx, err))

        if is_shell:
            stripped = line.lstrip()
            if not stripped.startswith("#"):
                m_curl = _CURL_RE.search(line)
                if m_curl:
                    args = m_curl.group(1)
                    if " -m " not in f" {args} " and "--max-time" not in args:
                        findings.append(
                            Finding("missing_http_timeout", str(path), idx, "curl command missing -m/--max-time")
                        )
                m_drun = _DOCKER_RUN_LATEST_RE.search(line)
                if m_drun:
                    findings.append(
                        Finding(
                            "unpinned_container_image",
                            str(path),
                            idx,
                            f"Container image uses mutable ':latest' tag: {m_drun.group(1)}",
                        )
                    )

    if is_shell and ("while [[ $# -gt 0 ]]" in text or "getopts " in text):
        if "--dry-run" not in text and "DRY_RUN" not in text:
            findings.append(
                Finding("missing_dry_run", str(path), 1, "CLI shell script missing '--dry-run' flag")
            )
    return findings


def scan_paths(paths: Iterable[Path]) -> list[Finding]:
    findings: list[Finding] = []
    for raw_path in paths:
        if not raw_path.exists():
            findings.append(Finding("missing_path", str(raw_path), 0, f"Path does not exist: {raw_path}"))
            continue
        files = [raw_path] if raw_path.is_file() else sorted(p for p in raw_path.rglob("*") if p.is_file())
        for fpath in files:
            if any(part in SKIP_DIRS for part in fpath.parts):
                continue
            try:
                text = fpath.read_text(encoding="utf-8")
            except (UnicodeDecodeError, OSError):
                continue
            findings.extend(check_text_lines(fpath, text))
            if fpath.suffix.lower() == ".py":
                findings.extend(check_python_file(fpath, text))
    return findings


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Static preflight safety checker for automate/ kits.")
    parser.add_argument("paths", nargs="*", default=["."], help="Files or directories to scan (default: .)")
    parser.add_argument("--json", action="store_true", help="Emit JSON output")
    parser.add_argument("--dry-run", action="store_true", help="List target paths without failing on findings")
    args = parser.parse_args(argv)

    targets = [Path(p) for p in args.paths]
    if args.dry_run:
        print(json.dumps({"dry_run": True, "targets": [str(t) for t in targets]}))
        return 0

    findings = scan_paths(targets)
    if args.json:
        print(json.dumps([asdict(f) for f in findings], indent=2))
    else:
        for f in findings:
            print(f"[FAIL] {f.path}:{f.line} ({f.rule}) {f.message}", file=sys.stderr)
        if not findings:
            print(f"preflight_check.py: PASS ({len(targets)} target(s) clean)")
    return 1 if findings else 0


if __name__ == "__main__":
    raise SystemExit(main())
