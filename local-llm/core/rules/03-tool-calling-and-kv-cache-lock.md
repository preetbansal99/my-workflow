# Rule 03 — Tool Calling, Loopback Security & KV-Cache Lock

## 1. Direct Agent Wiring (No Proxy Bloat or Prefix Cache-Busting)
- Connect coding agents directly to local runtimes supporting Anthropic Messages or native OpenAI tool endpoints:
  - **Claude Code -> `llama-server` / `vllm-mlx` / `oMLX` / `LM Studio 0.4.1+`:**
    ```bash
    export ANTHROPIC_BASE_URL="http://127.0.0.1:8080"
    export ANTHROPIC_AUTH_TOKEN="local-dev"
    unset ANTHROPIC_API_KEY
    export CLAUDE_CODE_ATTRIBUTION_HEADER=0
    export CLAUDE_CODE_TOTAL_TOKENS_REMINDER=off
    ```
    *Why those two flags matter:* `cch` attribution headers and dynamic token-count reminders mutate prompt prefixes between turns and destroy local KV-prefix cache hits!
- **Ollama Coding Defaults Fix:** Ollama defaults to small context (`2048`/`4096`) which silently truncates tool schemas and multi-file context. Always pin `OLLAMA_CONTEXT_LENGTH=32768` (or `>= 32768` inside `Modelfile` `PARAMETER num_ctx 32768`).

## 2. `llama-server` Mandatory Coding Flags
When launching `llama-server` for tool-calling or coding agents:
```bash
llama-server -m <model.gguf> \
  --host 127.0.0.1 --port 8080 \
  --jinja -fa on -np 1 \
  -ctk q8_0 -ctv q8_0 \
  --cache-ram 2048 \
  -c 32768
```
- **Bind Loopback Only (`--host 127.0.0.1`):** Never expose `0.0.0.0` unauthenticated on untrusted LANs/Wi-Fi.
- **No `q4_0` KV Cache for Tool Calling:** Aggressive 4-bit KV quantization corrupts JSON brackets, UUIDs, and tool arguments at long context; lock `-ctk q8_0 -ctv q8_0`.
- **Never Mix Custom `grammar` with `tools`:** Combining raw `--grammar` / `response_format` GBNF constraints with `tools` in `llama-server` breaks Jinja tool templates; if deterministic structured extraction is needed alongside `tools`, compile with `-DLLAMA_LLGUIDANCE=ON` and use native Jinja `--jinja` tool parsing or a separate structured-output pass (`Instructor`).

## 3. Upstream Jinja / Stop-Token Sanity
- Verify `finish_reason == "stop"` (or `"tool_calls"`) on first smoke probe (`verify_local_endpoint.py`). Repeated trailing `<|eot_id|>`, `<|im_end|>`, or runaway token loops mean mismatched Jinja `--jinja` / `--chat-template` or stale GGUF metadata.
