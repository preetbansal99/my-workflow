# UI, TUI, Replay & Control Plane Specification

> Surface streaming agent state, diff previews, HITL approvals, and live telemetry without coupling business logic to rendering.

## 1. UI & Terminal Surfaces

| Surface | Recommended Stack | When to Choose |
| --- | --- | --- |
| **Terminal UI (TypeScript / JS)** | **`anomalyco/opentui`** | Rich keyboard-first agent TUI matching OpenCode/Pi responsiveness |
| **Terminal UI (Go)** | **`charmbracelet/bubbletea`** | Crisp cross-platform single-binary CLI/TUI apps |
| **Terminal UI (Rust)** | **`ratatui/ratatui`** | Zero-GC low-latency interactive terminal dashboards |
| **Terminal UI (Python)** | **`Textualize/textual`** | Python-native TUIs with async workers, tables, and live markdown |
| **Web / Desktop Control Plane** | **`ag-ui-protocol/ag-ui`** + **`CopilotKit/openbot`** | Standardized streaming events, generative UI, tool diffs, and shared state |

## 2. Human-in-the-Loop, Replay & Observability Control Planes
- **Human Approval Routing (`humanlayer/humanlayer`):** Route high-risk `can_use_tool` / payment / infra approvals to Slack, Email, or Web UI with cryptographic state resume.
- **Deterministic Session Replay (`Continuum-AI-Corp/OrcaReplay`):** Capture event-sourced step logs (prompt hashes, tool inputs/outputs, sandbox diffs) so engineers can scrub and replay exact agent failures step-by-step.
- **OpenTelemetry Tracing & Evals Dashboards (`langfuse/langfuse`, `Arize-ai/phoenix`):** Emit GenAI OTel spans (`gen_ai.*`), prefix cache read/creation ratios, token costs, and latency percentiles (TTFT, step wall time) to a unified observability UI.
