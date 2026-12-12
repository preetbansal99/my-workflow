#!/usr/bin/env python3
"""Modal serverless GPU training runner with persistent volume checkpointing."""

from __future__ import annotations

import modal

app = modal.App("llm-finetune-runner")

ckpt_vol = modal.Volume.from_name("finetune-checkpoints", create_if_missing=True)
hf_cache_vol = modal.Volume.from_name("hf-hub-cache", create_if_missing=True)

image = (
    modal.Image.debian_slim(python_version="3.12")
    .pip_install(
        "torch>=2.5.0",
        "transformers>=4.51.0",
        "trl>=0.16.0",
        "peft>=0.15.0",
        "datasets>=3.0.0",
        "liger-kernel>=0.5.0",
        "huggingface_hub>=0.30.0",
    )
    .env({"HF_HOME": "/root/.cache/huggingface"})
)


@app.function(
    image=image,
    gpu="H100",
    timeout=60 * 60 * 6,
    volumes={
        "/checkpoints": ckpt_vol,
        "/root/.cache/huggingface": hf_cache_vol,
    },
    secrets=[modal.Secret.from_name("huggingface-secret")],
)
def run_sft_job(model_id: str, dataset_path: str, run_name: str, max_steps: int = -1) -> str:
    import subprocess
    import sys

    out_dir = f"/checkpoints/{run_name}"
    cmd = [
        sys.executable,
        "-m",
        "trl",
        "sft",
        "--model_name_or_path",
        model_id,
        "--dataset_name",
        dataset_path,
        "--output_dir",
        out_dir,
        "--bf16",
        "--use_peft",
        "--lora_r",
        "32",
        "--lora_alpha",
        "64",
        "--assistant_only_loss",
        "--save_steps",
        "100",
        "--max_steps",
        str(max_steps),
    ]
    subprocess.run(cmd, check=True)
    ckpt_vol.commit()
    return out_dir


@app.local_entrypoint()
def main(
    model: str = "Qwen/Qwen3-8B",
    dataset: str = "your-org/sft-dataset",
    run_name: str = "modal-sft-v1",
    max_steps: int = 200,
) -> None:
    saved_path = run_sft_job.remote(model, dataset, run_name, max_steps)
    print(f"Saved checkpoint volume path: {saved_path}")
