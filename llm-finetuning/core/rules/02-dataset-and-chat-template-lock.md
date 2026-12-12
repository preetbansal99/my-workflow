# Rule 02 — Dataset Hygiene & Chat-Template Lock

## 1. Dataset Provenance, Scrubbing & Contamination Control
- **Strict Split Isolation:** Keep `train/`, `val/`, and `test/` splits physically separate before any deduplication or augmentation. Run exact + near-dedup (MinHash / embedding similarity >= 0.85) across splits and drop leaked evaluation samples from `train/`.
- **Pre-Training PII Scrubbing:** Strip secrets, bearer tokens, emails, phones, and customer PII from raw logs before saving JSONL/Parquet artifacts. Never feed unredacted customer production traces into shared buckets or public HF repos.
- **Synthetic Provenance:** Tag synthetic rows with `source`, `generator_model`, `verifier_passed`, and cap synthetic-to-human ratios unless verified deterministically (compiler/test-pass/schema rejection sampling).

## 2. Chat-Template Lock (`{% generation %}` Loss Masking)
- **Never** invent ad-hoc prompt wrappers (`### Instruction:`) when the base model ships a Jinja `chat_template`. Always load and inspect `tokenizer.chat_template`.
- **Assistant-Only Loss:** Every trainable template MUST wrap assistant turn emissions in Jinja `{% generation %}...{% endgeneration %}` tags so TRL (`assistant_only_loss=True`) / Axolotl masks user, system, and tool-output tokens without `DataCollatorForCompletionOnlyLM`.
- **Single-Token BOS/EOS Round-Trip Check:** Tokenize a rendered conversation with `add_special_tokens=False` (since `apply_chat_template(..., tokenize=False)` already includes BOS/EOS where required) and check there is no duplicated BOS (`[BOS, BOS, ...]`) or missing trailing EOS/turn-stop token.

## 3. Tool-Calling & Thinking (`<think>`) Invariants
- **Consistent `tool_call.arguments` Type:** Ensure `arguments` matches the target model family's Jinja expectation across 100% of samples (e.g., `dict` object vs JSON-encoded `str`—never mix types inside one dataset).
- **Zero Orphan Tool Messages:** Every `tool` role message must follow an `assistant` message with matching `tool_calls`; verify `tool_call_id` continuity when multi-turn tools exist.
- **Unbroken `<think>...</think>` Blocks:** In reasoning SFT datasets, every opening `<think>` tag must have a balanced `</think>` before the final answer, and token budget (`max_seq_length`) must accommodate full CoT + answer without truncating EOS.

## 4. Mandatory Pre-Train Gate
Training CANNOT start until:
```bash
python3 .agents/scripts/validate_dataset.py --data <train.jsonl> --model <base_model_or_tokenizer_dir>
```
returns exit code `0`.
