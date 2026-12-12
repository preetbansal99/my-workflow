---
name: kestra-automation
description: Author, validate with kestractl, and deploy Git-native Kestra 2.1+ YAML flows with Postgres, Java 21 / 4 GiB baseline, built-in MCP, and Process/K8s runners.
---

# Kestra Automation Sub-Kit (2.1+)

Use this sub-kit for **Git-native YAML orchestration** on **Kestra 2.1+** backed by PostgreSQL.

## Files in This Sub-Kit
- [RULES.md](file:///Users/preetbansal/Downloads/my-workflow/automate/kestra/RULES.md) — GitOps flow rules, built-in MCP policy, `kestractl` CI validation, Java 21 / 4 GiB baseline, and DinD fallback runners.
- [docker-compose.yml](file:///Users/preetbansal/Downloads/my-workflow/automate/kestra/docker-compose.yml) — Kestra 2.1+ standalone/server + PostgreSQL stack.
- [flow-template.yaml](file:///Users/preetbansal/Downloads/my-workflow/automate/kestra/flow-template.yaml) — Validated flow starter with typed inputs, retries, `errors` handler, and Process runner option.

## Workflow

1. **Author flows in Git, never UI-only**
   - Keep every flow YAML under Git and sync namespaces via CI or Kestra Git sync.
2. **Validate in CI with `kestractl`**
   ```bash
   kestractl flow validate flows/
   ```
   - Reject unvalidated YAML before deployment.
3. **Connect agents via Kestra 2.1+ built-in MCP**
   - Use Kestra 2.1+'s native built-in MCP endpoint (`http://127.0.0.1:8080/mcp` / authenticated SSE/HTTP).
   - **Never** install or reference the archived `kestra-io/mcp-server-python` package.
4. **Select the right task runner when Docker-in-Docker is unavailable**
   - On rootless/unprivileged hosts or managed PaaS where `/var/run/docker.sock` (DinD) is unavailable, set `taskRunner.type: io.kestra.plugin.core.runner.Process` (or Kubernetes task runner in K8s clusters) instead of the Docker runner.
