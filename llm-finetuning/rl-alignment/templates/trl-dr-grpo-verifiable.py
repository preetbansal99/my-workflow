#!/usr/bin/env python3
"""TRL Dr. GRPO / DAPO verifiable RLVR template (no length normalization bias, decoupled high clip)."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any

from datasets import load_dataset
from trl import GRPOConfig, GRPOTrainer


ANSWER_RE = re.compile(r"<answer>\s*(.*?)\s*</answer>", re.DOTALL)


def extract_answer(text: str) -> str | None:
    match = ANSWER_RE.search(text)
    return match.group(1).strip() if match else None


def format_and_think_reward(completions: list[list[dict[str, str]]], **_kwargs: Any) -> list[float]:
    """Reward well-formed <think>...</think><answer>...</answer> outputs; penalize truncation."""
    rewards: list[float] = []
    for comp in completions:
        text = comp[0]["content"] if comp else ""
        has_think = "<think>" in text and "</think>" in text and text.find("<think>") < text.find("</think>")
        has_answer = extract_answer(text) is not None
        if has_think and has_answer:
            rewards.append(0.2)
        elif has_answer:
            rewards.append(0.05)
        else:
            rewards.append(-0.2)
    return rewards


def verifiable_exact_or_json_reward(
    completions: list[list[dict[str, str]]],
    ground_truth: list[str],
    **_kwargs: Any,
) -> list[float]:
    """Deterministic verifier reward (canonical JSON equality or normalized string match)."""
    rewards: list[float] = []
    for comp, target in zip(completions, ground_truth):
        text = comp[0]["content"] if comp else ""
        pred = extract_answer(text)
        if pred is None:
            rewards.append(0.0)
            continue
        if pred == target.strip():
            rewards.append(1.0)
            continue
        try:
            if json.loads(pred) == json.loads(target):
                rewards.append(1.0)
                continue
        except json.JSONDecodeError:
            pass
        rewards.append(0.0)
    return rewards


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run TRL Dr. GRPO + DAPO asymmetric clipping RLVR.")
    parser.add_argument("--model", required=True, help="SFT checkpoint or base model ID.")
    parser.add_argument("--train-file", type=Path, required=True, help="JSONL with prompt + ground_truth.")
    parser.add_argument("--output-dir", type=Path, default=Path("./outputs/rlvr-dr-grpo"))
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    ds = load_dataset("json", data_files={"train": str(args.train_file)})["train"]

    cfg = GRPOConfig(
        output_dir=str(args.output_dir),
        learning_rate=5e-6,
        per_device_train_batch_size=4,
        gradient_accumulation_steps=4,
        num_generations=8,
        max_completion_length=2048,
        loss_type="dr_grpo",
        scale_rewards=False,
        epsilon=0.2,
        epsilon_high=0.28,
        beta=0.0,
        bf16=True,
        use_vllm=True,
        vllm_mode="colocate",
        save_steps=50,
        logging_steps=1,
        report_to="trackio",
        seed=42,
    )

    trainer = GRPOTrainer(
        model=args.model,
        reward_funcs=[verifiable_exact_or_json_reward, format_and_think_reward],
        args=cfg,
        train_dataset=ds,
    )
    trainer.train()
    trainer.save_model(str(args.output_dir / "final"))


if __name__ == "__main__":
    main()
