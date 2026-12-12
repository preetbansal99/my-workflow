#!/usr/bin/env python3
"""Pre-training dataset hygiene, chat-template, BOS/EOS, tool-call, and <think> validator."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any


VALID_ROLES = {"system", "developer", "user", "assistant", "tool"}


def load_records(path: Path) -> list[dict[str, Any]]:
    text = path.read_text(encoding="utf-8")
    if path.suffix == ".jsonl":
        records = []
        for idx, line in enumerate(text.splitlines(), start=1):
            stripped = line.strip()
            if not stripped:
                continue
            try:
                obj = json.loads(stripped)
            except json.JSONDecodeError as exc:
                raise ValueError(f"Line {idx}: invalid JSON ({exc})") from exc
            if not isinstance(obj, dict):
                raise ValueError(f"Line {idx}: JSONL entry must be an object")
            records.append(obj)
        return records
    data = json.loads(text)
    if not isinstance(data, list):
        raise ValueError("JSON dataset must be a list of conversation objects")
    return data


def check_think_balance(content: str, row_idx: int, msg_idx: int, errors: list[str]) -> None:
    opens = content.count("<think>")
    closes = content.count("</think>")
    if opens != closes:
        errors.append(
            f"Row {row_idx} msg {msg_idx}: unbalanced <think> tags (<think>={opens}, </think>={closes})"
        )
        return
    if opens > 0:
        first_open = content.find("<think>")
        first_close = content.find("</think>")
        if first_close < first_open:
            errors.append(f"Row {row_idx} msg {msg_idx}: </think> appears before <think>")


def check_record_structure(
    row: dict[str, Any],
    row_idx: int,
    arg_types: set[str],
    errors: list[str],
) -> None:
    messages = row.get("messages")
    if not isinstance(messages, list) or not messages:
        errors.append(f"Row {row_idx}: missing or non-list 'messages'")
        return

    pending_tool_ids: set[str] | None = None
    saw_assistant_tool_call = False

    for msg_idx, msg in enumerate(messages):
        if not isinstance(msg, dict):
            errors.append(f"Row {row_idx} msg {msg_idx}: message must be an object")
            continue

        role = msg.get("role")
        if role not in VALID_ROLES:
            errors.append(f"Row {row_idx} msg {msg_idx}: invalid role {role!r}")
            continue

        content = msg.get("content")
        if isinstance(content, str) and role == "assistant":
            check_think_balance(content, row_idx, msg_idx, errors)

        tool_calls = msg.get("tool_calls")
        if role == "assistant" and tool_calls:
            if not isinstance(tool_calls, list):
                errors.append(f"Row {row_idx} msg {msg_idx}: tool_calls must be a list")
                continue
            saw_assistant_tool_call = True
            pending_tool_ids = set()
            for tc_idx, tc in enumerate(tool_calls):
                if not isinstance(tc, dict):
                    errors.append(f"Row {row_idx} msg {msg_idx} tc {tc_idx}: tool_call must be an object")
                    continue
                if "id" in tc and isinstance(tc["id"], str):
                    pending_tool_ids.add(tc["id"])
                fn = tc.get("function", tc)
                if not isinstance(fn, dict) or "name" not in fn:
                    errors.append(f"Row {row_idx} msg {msg_idx} tc {tc_idx}: missing function.name")
                    continue
                if "arguments" not in fn:
                    errors.append(f"Row {row_idx} msg {msg_idx} tc {tc_idx}: missing function.arguments")
                    continue
                args = fn["arguments"]
                if isinstance(args, dict):
                    arg_types.add("dict")
                elif isinstance(args, str):
                    arg_types.add("str")
                    try:
                        json.loads(args)
                    except json.JSONDecodeError as exc:
                        errors.append(
                            f"Row {row_idx} msg {msg_idx} tc {tc_idx}: tool_call.arguments string is not valid JSON ({exc})"
                        )
                else:
                    errors.append(
                        f"Row {row_idx} msg {msg_idx} tc {tc_idx}: unexpected arguments type {type(args).__name__}"
                    )
        elif role == "tool":
            if not saw_assistant_tool_call:
                errors.append(f"Row {row_idx} msg {msg_idx}: orphan 'tool' message with no prior assistant tool_calls")
            tc_id = msg.get("tool_call_id")
            if pending_tool_ids is not None and pending_tool_ids and isinstance(tc_id, str):
                if tc_id not in pending_tool_ids:
                    errors.append(
                        f"Row {row_idx} msg {msg_idx}: tool_call_id {tc_id!r} not in preceding assistant tool_calls"
                    )
        else:
            saw_assistant_tool_call = False
            pending_tool_ids = None


def check_tokenizer_template(
    records: list[dict[str, Any]],
    model_or_path: str,
    max_seq_length: int,
    sample_limit: int,
    require_gen_tag: bool,
    errors: list[str],
    warnings: list[str],
) -> None:
    try:
        from transformers import AutoTokenizer  # type: ignore
    except ImportError:
        warnings.append("transformers not installed in current Python env; skipped live tokenizer round-trip check.")
        return

    tokenizer = AutoTokenizer.from_pretrained(model_or_path, trust_remote_code=False)
    template = getattr(tokenizer, "chat_template", None)
    if not template:
        errors.append(f"Tokenizer {model_or_path!r} has empty chat_template; lock chat_template before training.")
        return

    if "{% generation %}" not in template or "{% endgeneration %}" not in template:
        msg = (
            "chat_template lacks Jinja '{% generation %}...{% endgeneration %}' tags required for "
            "native TRL SFTConfig(assistant_only_loss=True) loss masking (avoid DataCollatorForCompletionOnlyLM)."
        )
        if require_gen_tag:
            errors.append(msg)
        else:
            warnings.append(msg)

    bos_id = tokenizer.bos_token_id
    eos_id = tokenizer.eos_token_id
    over_budget = 0

    for idx, row in enumerate(records[:sample_limit], start=1):
        msgs = row.get("messages")
        if not isinstance(msgs, list) or not msgs:
            continue
        rendered = tokenizer.apply_chat_template(msgs, tokenize=False, add_generation_prompt=False)
        token_ids = tokenizer.encode(rendered, add_special_tokens=False)
        if not token_ids:
            errors.append(f"Row {idx}: chat_template produced 0 tokens")
            continue
        if bos_id is not None and len(token_ids) >= 2 and token_ids[0] == bos_id and token_ids[1] == bos_id:
            errors.append(
                f"Row {idx}: duplicate BOS token detected ([{bos_id}, {bos_id}, ...]) after apply_chat_template"
            )
        if eos_id is not None and token_ids[-1] != eos_id and not (tokenizer.eos_token and tokenizer.eos_token in rendered[-24:]):
            warnings.append(f"Row {idx}: rendered sample does not end cleanly with eos_token ({tokenizer.eos_token!r})")
        if len(token_ids) > max_seq_length:
            over_budget += 1

    if over_budget:
        warnings.append(
            f"{over_budget}/{min(len(records), sample_limit)} sampled rows exceed max_seq_length={max_seq_length}; raise limit or filter before packing."
        )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Validate fine-tuning dataset and chat_template invariants.")
    parser.add_argument("--data", required=True, type=Path, help="Path to JSONL or JSON dataset file.")
    parser.add_argument("--model", default="", help="Optional HF model ID or local tokenizer directory for template checks.")
    parser.add_argument("--max-seq-length", type=int, default=4096, help="Max token length check threshold.")
    parser.add_argument("--sample-limit", type=int, default=200, help="Max rows to tokenize during template check.")
    parser.add_argument("--require-generation-tag", action="store_true", help="Fail if chat_template omits Jinja generation tags ({%% generation %%}).")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    if not args.data.exists():
        print(f"ERROR: Dataset file not found: {args.data}", file=sys.stderr)
        return 2

    try:
        records = load_records(args.data)
    except Exception as exc:  # noqa: BLE001
        print(f"ERROR: Failed to load dataset: {exc}", file=sys.stderr)
        return 2

    if not records:
        print("ERROR: Dataset is empty (0 records).", file=sys.stderr)
        return 2

    errors: list[str] = []
    warnings: list[str] = []
    arg_types: set[str] = set()

    for idx, row in enumerate(records, start=1):
        check_record_structure(row, idx, arg_types, errors)

    if len(arg_types) > 1:
        errors.append(
            f"Mixed tool_call.arguments types detected across dataset ({sorted(arg_types)}); normalize to uniform dict OR JSON str."
        )

    if args.model:
        check_tokenizer_template(
            records=records,
            model_or_path=args.model,
            max_seq_length=args.max_seq_length,
            sample_limit=args.sample_limit,
            require_gen_tag=args.require_generation_tag,
            errors=errors,
            warnings=warnings,
        )

    for w in warnings:
        print(f"WARN: {w}", file=sys.stderr)
    for e in errors:
        print(f"ERROR: {e}", file=sys.stderr)

    print(
        f"Checked {len(records)} records | errors={len(errors)} | warnings={len(warnings)} | arg_types={sorted(arg_types) or ['none']}"
    )
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
