# Rule 02 — Hardware Sizing, MoE Footprint & Unified Memory Caps

## 1. Full Footprint Budget Formula
Before picking a quant (`Q4_K_M`, `Q5_K_M`, `Q6_K`, `Q8_0`, `4-bit` MLX) or context length (`32K`–`128K`), verify total RAM/VRAM with `.agents/scripts/hardware_probe.sh` (`llmfit`, `uvx hf-mem`, or `gguf-parser-go`):

$$\text{Total Memory} = \text{Total Weights (NOT Active MoE Params)} + \text{KV Cache}(L_{\text{ctx}}, n_{\text{kv}}, d_{\text{head}}, \text{q8\_0}) + \text{Compute Scratch (1–3 GB)} + \text{OS Reserve}$$

- **MoE Trap:** A `30B-A3B` or `120B-A12B` Mixture-of-Experts model STILL requires memory for **all total parameters** in RAM/VRAM—only FLOPs/bandwidth scale with active parameters.
- **KV Cache Scaling:** Coding agents at `32K–64K` context consume gigabytes of KV cache. Quantizing KV cache (`-ctk q8_0 -ctv q8_0` in `llama-server`) cuts KV footprint by ~50% with negligible accuracy loss; never default to `q4_0` KV cache on tool-calling models.

## 2. macOS Apple Silicon Wired Memory Cap (`iogpu.wired_limit_mb`)
- macOS caps GPU wired allocation below physical RAM by default (~67–75%). Raising `iogpu.wired_limit_mb` temporarily via `sudo sysctl iogpu.wired_limit_mb=<MB>` helps large GGUF/MLX weights stay resident—**ONLY** if you leave **4–8 GB** unallocated for macOS WindowServer, Finder, Spotlight, and browser processes.
- **Hard Guardrail:** NEVER push `wired_limit_mb` within 2–3 GB of physical RAM (triggers kernel panic / watchdog reboot / severe WindowServer freeze).

| Unified RAM | Safe Max `wired_limit_mb` (Leave 4–8 GB) | Practical Max Model Class (`32K+` ctx) |
| :--- | :--- | :--- |
| 16 GB | `11264` (11 GB max, prefer 10 GB) | 7B–9B Q4_K_M / MLX 4-bit |
| 24 GB | `18432` (18 GB) | 14B Q4_K_M or 22B Q4_K_M (tight ctx) |
| 36 GB | `28672` (28 GB) | 30B-A3B Q4_K_M or 24B–32B Q4/Q5 |
| 64 GB | `57344` (56 GB) | 32B Q6/Q8, 70B Q4_K_M (moderate ctx) |
| 128 GB+ | `RAM_MB - 8192` | 70B–120B MoE Q4/Q6 at `64K+` ctx |

## 3. Single-Slot Concurrency on Local Workstations
- Unless serving multiple concurrent users on a dedicated GPU server, run single-slot (`-np 1` in `llama-server`) so 100% of KV cache memory goes to one deep context window instead of fragmenting `N` parallel slots.
