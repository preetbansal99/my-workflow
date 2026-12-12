#!/usr/bin/env python3
"""Unsloth + TRL SFT template using native chat_template {% generation %} assistant_only_loss."""

from __future__ import annotations

import argparse
from pathlib import Path

from datasets import load_dataset
from unsloth import FastLanguageModel
from trl import SFTConfig, SFTTrainer


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run Unsloth + TRL SFT with assistant-only loss.")
    parser.add_argument("--model", default="Qwen/Qwen3-8B")
    parser.add_argument("--train-file", type=Path, required=True)
    parser.add_argument("--eval-file", type=Path, default=None)
    parser.add_argument("--output-dir", type=Path, default=Path("./outputs/unsloth-sft"))
    parser.add_argument("--max-seq-length", type=int, default=4096)
    parser.add_argument("--epochs", type=float, default=3.0)
    parser.add_argument("--lr", type=float, default=2e-4)
    parser.add_argument("--lora-r", type=int, default=32)
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    model, tokenizer = FastLanguageModel.from_pretrained(
        model_name=args.model,
        max_seq_length=args.max_seq_length,
        dtype=None,
        load_in_4bit=True,
    )

    chat_tpl = getattr(tokenizer, "chat_template", "") or ""
    if "{% generation %}" not in chat_tpl:
        raise ValueError(
            "Tokenizer chat_template lacks '{% generation %}' tags required for native SFTConfig(assistant_only_loss=True)."
        )

    model = FastLanguageModel.get_peft_model(
        model,
        r=args.lora_r,
        lora_alpha=args.lora_r * 2,
        lora_dropout=0.0,
        target_modules=["q_proj", "k_proj", "v_proj", "o_proj", "gate_proj", "up_proj", "down_proj"],
        use_gradient_checkpointing="unsloth",
        random_state=42,
    )

    data_files: dict[str, str] = {"train": str(args.train_file)}
    if args.eval_file is not None:
        data_files["eval"] = str(args.eval_file)
    ds = load_dataset("json", data_files=data_files)

    cfg = SFTConfig(
        output_dir=str(args.output_dir),
        max_length=args.max_seq_length,
        per_device_train_batch_size=2,
        gradient_accumulation_steps=8,
        num_train_epochs=args.epochs,
        learning_rate=args.lr,
        lr_scheduler_type="cosine",
        warmup_ratio=0.05,
        neftune_noise_alpha=5.0,
        bf16=True,
        packing=True,
        assistant_only_loss=True,
        save_strategy="steps",
        save_steps=100,
        eval_strategy="steps" if args.eval_file else "no",
        eval_steps=100,
        logging_steps=5,
        report_to="trackio",
        seed=42,
    )

    trainer = SFTTrainer(
        model=model,
        processing_class=tokenizer,
        train_dataset=ds["train"],
        eval_dataset=ds.get("eval"),
        args=cfg,
    )
    trainer.train()
    model.save_pretrained(str(args.output_dir / "adapter"))
    tokenizer.save_pretrained(str(args.output_dir / "adapter"))


if __name__ == "__main__":
    main()
