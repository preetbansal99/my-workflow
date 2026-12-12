#!/usr/bin/env python3
"""
RUN_EVAL.PY - Run skill triggering evals using OpenClaw agent CLI

Takes an eval set (test queries) and runs them via OpenClaw's agent CLI.
Outputs results as JSON, showing whether the skill triggered for each query.
"""

import argparse
import json
import subprocess
import sys
from pathlib import Path


def parse_skill_md(skill_path: Path) -> tuple[str, str, str]:
    """Parse a SKILL.md file, returning (name, description, full_content)."""
    content = (skill_path / "SKILL.md").read_text()
    lines = content.split("\n")

    if lines[0].strip() != "---":
        raise ValueError("SKILL.md missing frontmatter (no opening ---)")

    end_idx = None
    for i, line in enumerate(lines[1:], start=1):
        if line.strip() == "---":
            end_idx = i
            break

    if end_idx is None:
        raise ValueError("SKILL.md missing frontmatter (no closing ---)")

    name = ""
    description = ""
    frontmatter_lines = lines[1:end_idx]
    i = 0
    while i < len(frontmatter_lines):
        line = frontmatter_lines[i]
        if line.startswith("name:"):
            name = line[len("name:") :].strip().strip('"').strip("'")
        elif line.startswith("description:"):
            value = line[len("description:") :].strip()
            if value in (">", "|", ">-", "|-"):
                continuation_lines: list[str] = []
                i += 1
                while i < len(frontmatter_lines) and (
                    frontmatter_lines[i].startswith("  ")
                    or frontmatter_lines[i].startswith("\t")
                ):
                    continuation_lines.append(frontmatter_lines[i].strip())
                    i += 1
                description = " ".join(continuation_lines)
                continue
            else:
                description = value.strip('"').strip("'")
        i += 1

    return name, description, content


def run_single_query(
    query: str,
    skill_name: str,
    agent_id: str,
    timeout: int = 60,
) -> bool:
    """Run a single query via OpenClaw agent CLI and return whether skill triggered.

    Creates a new session via `openclaw agent` and parses the output
    to check if the skill's .md file was read.
    """
    try:
        result = subprocess.run(
            ["openclaw", "agent", "--agent", agent_id, "--message", query, "--json"],
            capture_output=True,
            text=True,
            timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        return False
    except Exception as e:
        print(f"Warning: query failed: {e}", file=sys.stderr)
        return False

    if result.returncode != 0:
        print(f"Warning: OpenClaw agent failed: {result.stderr}", file=sys.stderr)
        return False

    try:
        response = json.loads(result.stdout)
        session_id = (
            response.get("result", {})
            .get("meta", {})
            .get("agentMeta", {})
            .get("sessionId")
        )
        if not session_id:
            return False

        session_dir = Path.home() / ".openclaw" / "agents" / agent_id / "sessions"
        session_file = session_dir / f"{session_id}.jsonl"

        if not session_file.exists():
            return False

        skill_file_pattern = f"/{skill_name}/SKILL.md"
        with open(session_file, "r") as f:
            for line in f:
                try:
                    event = json.loads(line)
                    if event.get("type") == "message":
                        content = event.get("message", {}).get("content", [])
                        for item in content:
                            if (
                                item.get("type") == "toolCall"
                                and item.get("name") == "read"
                            ):
                                path = item.get("arguments", {}).get("path", "")
                                if (
                                    skill_file_pattern in path
                                    or f"{skill_name}.md" in path
                                ):
                                    return True
                except json.JSONDecodeError:
                    continue

        return False
    except json.JSONDecodeError:
        return False
    except Exception as e:
        print(f"Warning: Failed to parse response: {e}", file=sys.stderr)
        return False


def run_eval(
    eval_set: list[dict],
    skill_name: str,
    agent_id: str,
    num_workers: int = 1,
    timeout: int = 60,
    runs_per_query: int = 1,
    trigger_threshold: float = 0.5,
) -> dict:
    """Run the full eval set and return results."""
    results = []

    for item in eval_set:
        triggers = []
        for run_idx in range(runs_per_query):
            triggered = run_single_query(
                item["query"],
                skill_name,
                agent_id,
                timeout,
            )
            triggers.append(triggered)

        trigger_rate = sum(triggers) / len(triggers) if triggers else 0.0
        should_trigger = item["should_trigger"]
        if should_trigger:
            did_pass = trigger_rate >= trigger_threshold
        else:
            did_pass = trigger_rate < trigger_threshold

        results.append(
            {
                "query": item["query"],
                "should_trigger": should_trigger,
                "trigger_rate": trigger_rate,
                "triggers": sum(triggers),
                "runs": len(triggers),
                "pass": did_pass,
            }
        )

    passed = sum(1 for r in results if r["pass"])
    total = len(results)

    return {
        "skill_name": skill_name,
        "description": "",
        "results": results,
        "summary": {
            "total": total,
            "passed": passed,
            "failed": total - passed,
        },
    }


def main():
    parser = argparse.ArgumentParser(
        description="Run skill triggering eval using OpenClaw agent CLI"
    )
    parser.add_argument("--eval-set", required=True, help="Path to eval set JSON file")
    parser.add_argument("--skill-path", required=True, help="Path to skill directory")
    parser.add_argument(
        "--agent-id", default="main", help="OpenClaw agent ID to use (default: main)"
    )
    parser.add_argument(
        "--description", default=None, help="Override description to test"
    )
    parser.add_argument(
        "--timeout",
        type=int,
        default=60,
        help="Timeout per query in seconds (default: 60)",
    )
    parser.add_argument(
        "--runs-per-query",
        type=int,
        default=1,
        help="Number of runs per query (default: 1)",
    )
    parser.add_argument(
        "--trigger-threshold",
        type=float,
        default=0.5,
        help="Trigger rate threshold (default: 0.5)",
    )
    parser.add_argument(
        "--verbose", action="store_true", help="Print progress to stderr"
    )
    args = parser.parse_args()

    eval_set = json.loads(Path(args.eval_set).read_text())
    skill_path = Path(args.skill_path)

    if not (skill_path / "SKILL.md").exists():
        print(f"Error: No SKILL.md found at {skill_path}", file=sys.stderr)
        sys.exit(1)

    name, original_description, content = parse_skill_md(skill_path)
    description = args.description or original_description

    if args.verbose:
        print(f"Evaluating: {description}", file=sys.stderr)

    output = run_eval(
        eval_set=eval_set,
        skill_name=name,
        agent_id=args.agent_id,
        timeout=args.timeout,
        runs_per_query=args.runs_per_query,
        trigger_threshold=args.trigger_threshold,
    )
    output["description"] = description

    if args.verbose:
        summary = output["summary"]
        print(
            f"Results: {summary['passed']}/{summary['total']} passed",
            file=sys.stderr,
        )
        for r in output["results"]:
            status = "PASS" if r["pass"] else "FAIL"
            rate_str = f"{r['triggers']}/{r['runs']}"
            print(
                f"  [{status}] rate={rate_str} expected={r['should_trigger']}: {r['query'][:70]}",
                file=sys.stderr,
            )

    print(json.dumps(output, indent=2))


if __name__ == "__main__":
    main()
