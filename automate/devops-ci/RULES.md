# DevOps & CI/CD Automation Rules

1. **Alerts Wake Agents:** All CI/incident agents must be event-driven (`issues`, `pull_request`, `workflow_run`, alert webhooks). No idle polling loops.
2. **Strict Read/Write Job Split:** Investigation jobs MUST declare `contents: read` only, emit a schema-validated JSON artifact (`issue-contract.schema.json`), and hand off to a separate isolated Safe Outputs job for any GitHub mutation.
3. **Draft PRs & Human Merge Gate Only:** Safe Outputs jobs may open **Draft PRs** or post triage comments, and MUST NEVER auto-approve PRs, bypass branch protection, or auto-merge.
4. **Loop Prevention:** Authenticate Safe Outputs with `GITHUB_TOKEN` and enforce explicit `github.actor != 'github-actions[bot]'` and `!contains(..., '[skip ci]')` job conditions.
5. **Runner & Network Hardening:** Run `drop-sudo` on disposable runners before agent execution, use short-lived OIDC tokens instead of static secrets, and enforce a **Squid AWF egress allowlist** on investigation jobs.
6. **SHA-Pin All Actions:** Every `uses:` reference in GitHub Actions workflows MUST be pinned to a 40-character commit SHA.
7. **Approved Engines Only:** Use **HolmesGPT (CNCF)** in strict read-only RBAC mode (`holmesgpt-readonly-values.yaml`) for K8s RCA, and **`dagger/dagger`** for containerized test sandboxes. Never use `dagger/container-use` or `joesarre/claude-code-action`.
