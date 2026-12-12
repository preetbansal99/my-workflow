#!/usr/bin/env python3
"""10-step pre-flight smoke gate: loss decrease, NaN/Inf grad_norm watchdog, and deterministic checkpoint reload."""

from __future__ import annotations

import argparse
import json
import math
import shutil
import sys
import tempfile
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run a 10-step micro-training smoke gate before full GPU runs.")
    parser.add_argument("--model", default="", help="HF model ID or local checkpoint for real micro-LoRA smoke run.")
    parser.add_argument("--data", type=Path, default=None, help="JSONL training dataset slice (uses first 8 rows).")
    parser.add_argument("--output-dir", type=Path, default=None, help="Checkpoint output directory (temp dir if omitted).")
    parser.add_argument("--steps", type=int, default=10, help="Number of smoke optimization steps (default: 10).")
    parser.add_argument("--lr", type=float, default=2e-4, help="Smoke learning rate.")
    parser.add_argument("--synthetic", action="store_true", help="Run a lightweight PyTorch LoRA-like self-test without downloading weights.")
    return parser.parse_args()


def run_synthetic_smoke(steps: int, lr: float, out_dir: Path) -> int:
    try:
        import torch
        import torch.nn as nn
    except ImportError as exc:
        print(f"ERROR: PyTorch is required for smoke_test_gate.py ({exc})", file=sys.stderr)
        return 2

    torch.manual_seed(42)
    base = nn.Linear(16, 16, bias=False)
    for p in base.parameters():
        p.requires_grad_(False)
    lora_a = nn.Parameter(torch.randn(16, 4) * 0.05)
    lora_b = nn.Parameter(torch.zeros(4, 16))
    opt = torch.optim.AdamW([lora_a, lora_b], lr=lr * 25.0)

    x = torch.randn(8, 16)
    target = x @ torch.randn(16, 16)
    losses: list[float] = []

    for step in range(1, steps + 1):
        opt.zero_grad()
        pred = x @ (base.weight.t() + (lora_a @ lora_b))
        loss = torch.nn.functional.mse_loss(pred, target)
        if not torch.isfinite(loss):
            print(f"FAIL: step {step} produced non-finite loss {loss.item()}", file=sys.stderr)
            return 1
        loss.backward()
        grad_norm = torch.nn.utils.clip_grad_norm_([lora_a, lora_b], max_norm=1.0).item()
        if not math.isfinite(grad_norm):
            print(f"FAIL: step {step} produced non-finite grad_norm {grad_norm}", file=sys.stderr)
            return 1
        opt.step()
        losses.append(float(loss.item()))

    if not (losses[-1] < losses[0]):
        print(f"FAIL: loss did not decrease over {steps} steps (start={losses[0]:.4f}, end={losses[-1]:.4f})", file=sys.stderr)
        return 1

    ckpt = out_dir / "smoke_lora.pt"
    torch.save({"base": base.state_dict(), "lora_a": lora_a.detach().clone(), "lora_b": lora_b.detach().clone()}, ckpt)
    with torch.no_grad():
        pre_out = x @ (base.weight.t() + (lora_a @ lora_b))

    loaded = torch.load(ckpt, weights_only=True)
    with torch.no_grad():
        post_out = x @ (loaded["base"]["weight"].t() + (loaded["lora_a"] @ loaded["lora_b"]))

    if not torch.allclose(pre_out, post_out, atol=1e-6):
        print("FAIL: reloaded checkpoint outputs diverged from pre-save pass", file=sys.stderr)
        return 1

    print(f"PASS [synthetic]: steps={steps} loss={losses[0]:.4f}->{losses[-1]:.4f} reload_delta=0.0")
    return 0


def run_model_smoke(model_id: str, data_path: Path, steps: int, lr: float, out_dir: Path) -> int:
    try:
        import torch
        from datasets import Dataset
        from peft import LoraConfig
        from transformers import AutoModelForCausalLM, AutoTokenizer, TrainerCallback
        from trl import SFTConfig, SFTTrainer
    except ImportError as exc:
        print(
            f"ERROR: Missing training dependencies ({exc}). Install transformers, peft, trl, datasets, torch.",
            file=sys.stderr,
        )
        return 2

    rows = []
    for line in data_path.read_text(encoding="utf-8").splitlines():
        if line.strip():
            rows.append(json.loads(line))
        if len(rows) >= 8:
            break
    if not rows:
        print("ERROR: No rows loaded from --data", file=sys.stderr)
        return 2

    tokenizer = AutoTokenizer.from_pretrained(model_id, trust_remote_code=False)
    if tokenizer.pad_token is None:
        tokenizer.pad_token = tokenizer.eos_token

    dtype = torch.bfloat16 if (torch.cuda.is_available() and torch.cuda.is_bf16_supported()) else torch.float32
    model = AutoModelForCausalLM.from_pretrained(model_id, torch_dtype=dtype, device_map="auto")
    dataset = Dataset.from_list(rows)

    history: list[tuple[float, float]] = []

    class WatchdogCallback(TrainerCallback):
        def on_log(self, _args, state, control, logs=None, **_kwargs):
            if not logs:
                return
            loss = logs.get("loss")
            gnorm = logs.get("grad_norm", 0.0)
            if loss is not None:
                if not math.isfinite(loss) or not math.isfinite(gnorm):
                    control.should_training_stop = True
                    raise RuntimeError(f"Non-finite training metric at step {state.global_step}: loss={loss}, grad_norm={gnorm}")
                history.append((float(loss), float(gnorm)))

    cfg = SFTConfig(
        output_dir=str(out_dir),
        max_steps=steps,
        per_device_train_batch_size=1,
        gradient_accumulation_steps=1,
        learning_rate=lr,
        logging_steps=1,
        save_strategy="no",
        bf16=(dtype == torch.bfloat16),
        assistant_only_loss=("{% generation %}" in (tokenizer.chat_template or "")),
        report_to="none",
        seed=42,
    )
    peft_cfg = LoraConfig(
        r=8,
        lora_alpha=16,
        lora_dropout=0.0,
        target_modules=["q_proj", "k_proj", "v_proj", "o_proj", "gate_proj", "up_proj", "down_proj"],
        task_type="CAUSAL_LM",
    )

    trainer = SFTTrainer(
        model=model,
        args=cfg,
        train_dataset=dataset,
        processing_class=tokenizer,
        peft_config=peft_cfg,
        callbacks=[WatchdogCallback()],
    )
    trainer.train()

    if len(history) < 2 or not (history[-1][0] < history[0][0]):
        print(f"FAIL: smoke loss failed to drop cleanly: {history}", file=sys.stderr)
        return 1

    adapter_dir = out_dir / "smoke_adapter"
    trainer.save_model(str(adapter_dir))
    tokenizer.save_pretrained(str(adapter_dir))

    sample_msgs = rows[0]["messages"][:1]
    inputs = tokenizer.apply_chat_template(sample_msgs, tokenize=True, add_generation_prompt=True, return_tensors="pt").to(model.device)
    model.eval()
    with torch.no_grad():
        pre_tok = model.generate(inputs, max_new_tokens=8, do_sample=False)

    del trainer, model
    from peft import AutoPeftModelForCausalLM

    reloaded = AutoPeftModelForCausalLM.from_pretrained(str(adapter_dir), torch_dtype=dtype, device_map="auto")
    reloaded.eval()
    with torch.no_grad():
        post_tok = reloaded.generate(inputs.to(reloaded.device), max_new_tokens=8, do_sample=False)

    if pre_tok.tolist() != post_tok.tolist():
        print("FAIL: reloaded adapter greedy decode diverged from pre-save model", file=sys.stderr)
        return 1

    print(
        f"PASS [model={model_id}]: steps={steps} loss={history[0][0]:.4f}->{history[-1][0]:.4f} deterministic_reload=ok"
    )
    return 0


def main() -> int:
    args = parse_args()
    cleanup = args.output_dir is None
    out_dir = args.output_dir or Path(tempfile.mkdtemp(prefix="smoke_gate_"))
    out_dir.mkdir(parents=True, exist_ok=True)
    try:
        if args.synthetic:
            return run_synthetic_smoke(args.steps, args.lr, out_dir)
        if not args.model or args.data is None:
            print("ERROR: Provide --model and --data (or pass --synthetic for local PyTorch self-test).", file=sys.stderr)
            return 2
        return run_model_smoke(args.model, args.data, args.steps, args.lr, out_dir)
    finally:
        if cleanup and out_dir.exists():
            shutil.rmtree(out_dir, ignore_errors=True)


if __name__ == "__main__":
    raise SystemExit(main())
