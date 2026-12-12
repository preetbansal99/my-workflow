# Chatbot Overlay — TypeScript Full-Stack SaaS (`ts-saas`)

> Appended to `core/AGENTS.md` for Next.js / Vite TypeScript SaaS chatbots & embeddable customer widgets.

## 1. Default TypeScript Stack
- **Agent SDK & Streaming Runtime:** **Vercel AI SDK v6 (`ToolLoopAgent`) / v7 (durable `WorkflowAgent`)** OR **Mastra (`mastra-ai/mastra`)** when multi-step Observational Memory + typed graph workflows are primary.
- **Chat UX & Protocol:** **`assistant-ui`** (with all primitives/markdown/generative-ui/tools patterns) OR **`CopilotKit`** speaking **AG-UI 1.0 (`ag-ui-protocol/ag-ui`)** over SSE/WebSockets.
- **Markdown Rendering Safety:** Render streamed markdown via **`vercel/streamdown`** paired with **`rehype-harden`** (strictly sanitize links, block `javascript:`/`data:` URIs, strip unsafe HTML/SVG injection).
- **Hard EOL Ban Reminder:** NEVER install deprecated `vercel/ai-elements` (merged into `shadcn/ui` Nov 2026) or `@stripe/mcp` (use hosted `https://mcp.stripe.com`).

## 2. Durable Side Effects & HITL Suspensions
- **Never execute unjournaled side effects directly inside transient API route handlers.**
- Journal every LLM turn, side-effecting tool execution, payment/refund call, and **human-in-the-loop (HITL) approval wait** using:
  - **Restate (`restatedev/agentlib`)**: durable TypeScript execution + zero-compute serverless suspend/resume during HITL approvals, OR
  - **Inngest**: `step.run(...)` with per-conversation `singleton` concurrency and idempotent step keys.
- Guarantee crashes, timeouts, or redeploys can NEVER double-charge, double-refund, or duplicate CRM/email writes.

## 3. Embeddable Client-Site Widget Rules
- Use the architecture in `templates/widget-shadow-dom-csp.md` (Shadow DOM launcher button + isolated cross-origin `<iframe>` with strict `frame-ancestors` CSP + server-side domain-whitelisted proxy).
- Never bundle API keys, workspace secrets, or unvalidated `tenant_id` selectors in client-side widget JS.
