---
name: devops-ci
description: "Event-driven CI/CD and incident-triage automation splitting read-only investigation (contents: read, drop-sudo, OIDC, Squid AWF egress allowlist, SHA-pinned actions, HolmesGPT RCA, dagger/dagger sandbox) from isolated Safe Outputs write jobs (Draft PRs only, human merge gate, loop prevention)."
---

# DevOps, CI/CD & Incident Triage Skill

Agents in CI/CD and operations must follow **"alerts wake agents"**: trigger strictly on webhook/alert/PR events rather than idle polling, split untrusted read-only analysis from privileged writes, and enforce deterministic schema contracts between stages.

## Core Architecture: Split Read-Only Investigation vs. Safe Outputs

1. **Event-Driven Wakeups Only:** Trigger workflows on `pull_request`, `issues`, `workflow_run`, or alert webhooks (Alertmanager/PagerDuty/Sentry). Never schedule polling LLM jobs in CI.
2. **Stage 1 — Read-Only Investigation Job (`investigate`):**
   - `permissions: { contents: read }` (least privilege; zero write scopes).
   - Disposable runners with **`drop-sudo`** (`sudo -k` / remove passwordless sudoers) before running agent reasoning.
   - Authenticate cloud calls via short-lived **OIDC** (`aws-actions/configure-aws-credentials` / GCP Workload Identity), never static long-lived secrets.
   - Route outbound HTTP through a **Squid AWF (Agent Workflow Firewall) egress allowlist** so prompt-injected code cannot exfiltrate tokens or artifacts.
   - **SHA-pin every GitHub Action** to an immutable 40-character commit SHA.
   - Validate the agent's structured output against `issue-contract.schema.json` before passing it downstream.
3. **Stage 2 — Isolated Safe Outputs Write Job (`safe-outputs`):**
   - Runs in a separate job with no untrusted code checkout/execution, consuming only the validated JSON artifact from Stage 1.
   - Uses `GITHUB_TOKEN` (whose events prevent recursive workflow triggers) plus explicit **actor + `[skip ci]` loop prevention** guards.
   - May only create **Draft PRs** (`draft: true`), apply triage labels, or post bounded summaries.
   - **Never** auto-approve PRs (`gh pr review --approve`), **never** push directly to protected branches, and **always** enforce a human merge gate.

## Approved Investigation & Sandbox Engines

- **Incident RCA:** **HolmesGPT** (CNCF) deployed via `holmesgpt-readonly-values.yaml` with strict read-only Kubernetes RBAC (`get`/`list`/`watch` only; no `pods/exec`, `delete`, or `patch`).
- **Containerized Build/Test Sandbox:** **`dagger/dagger`** for reproducible isolated test execution inside CI.
- **Explicitly Disallowed:** Never use `dagger/container-use` or `joesarre/claude-code-action` in production workflows.
