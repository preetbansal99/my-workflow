# OpenCode → local model (the second door)

Claude Code and OpenCode reach the *same* local Ollama server through **two different doors**, and knowing which door each uses is the whole trick.

| | Claude Code | OpenCode |
|---|---|---|
| Endpoint it speaks | Ollama's **Anthropic** API (`/v1/messages`) | Ollama's **OpenAI-compatible** API (`/v1`) |
| How you point it | three `ANTHROPIC_*` env vars | a provider block in `opencode.json` |
| Base URL | `http://localhost:11434` (bare — it appends `/v1/messages`) | `http://localhost:11434/v1` (the `/v1` suffix is **required**) |
| Easy button | `ollama launch claude` | `ollama launch opencode` |

So the same box, the same model, the same port — but Claude Code talks to it as if it were Anthropic, and OpenCode talks to it as if it were OpenAI. Ollama serves both faces at once.

## The manual, version-stable wiring

OpenCode has **no built-in Ollama provider**. You register one with the `@ai-sdk/openai-compatible` package, pointed at Ollama's OpenAI-compatible endpoint. Put this in `~/.config/opencode/opencode.json` (global) or `opencode.json` in your project root (both JSON and JSONC are accepted):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (local)",
      "options": { "baseURL": "http://localhost:11434/v1" },
      "models": {
        "qwen3-coder": { "name": "Qwen3 Coder (local)" }
      }
    }
  },
  "model": "ollama/qwen3-coder"
}
```

Then either set the top-level `"model": "ollama/<id>"` as above, or pick it at runtime with the `/models` command inside OpenCode.

## The four things that trip people up

1. **The `/v1` suffix is not optional.** `http://localhost:11434` (Claude Code's form) is the *wrong* base URL for OpenCode — it needs `http://localhost:11434/v1`, and it is NOT the Anthropic-compatible path.
2. **The model id must match a pulled model.** The key under `provider.ollama.models` (e.g. `qwen3-coder`) has to be a tag you have actually run `ollama pull` for, or selection fails silently.
3. **Windows:** use `http://127.0.0.1:11434/v1`, not `localhost` — `localhost` can resolve to IPv6 and miss Ollama.
4. **If it complains about a missing API key,** add a dummy `"apiKey": "ollama"` inside `options`. Ollama ignores it.

If tool calls misbehave, the cause is almost always the same one that bites Claude Code: too small a context window. Rebuild the model with `num_ctx` ≥ 32768 (`scripts/make-model.sh`), or the agent's tool-call instructions get truncated.

## The easy button

`ollama launch opencode` writes/uses this same config and starts OpenCode for you — the fast path. The manual block above is the portable form to teach, and the one to reach for when the easy button's assumptions do not match your setup.

> OpenCode moves fast (it is the SST fork of the original project). Before you pin this block into anything, re-check it against **opencode.ai/docs/providers** and **docs.ollama.com/integrations/opencode**.
