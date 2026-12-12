# Kestra Hard Rules & Guardrails

1. **Git-Native YAML Flows**
   - All flows must be authored as declarative YAML in Git (`flow-template.yaml` pattern) and deployed via CI/Git sync—no unversioned production UI edits.

2. **Kestra 2.1+ Built-In MCP Only**
   - Always use **Kestra 2.1+ built-in MCP** for AI agent integration and flow inspection.
   - **Never** use the archived `kestra-io/mcp-server-python` repository.

3. **`kestractl` CI Validation Gate**
   - Every PR/push touching flow YAML must pass `kestractl flow validate` before merge or sync.

4. **Host Baseline (`4 GiB RAM` / `Java 21`)**
   - Run Kestra on **Java 21** (bundled in official `kestra/kestra:v2.1.0+` images) with at least **4 GiB RAM** allocated to the host/container stack (`JAVA_OPTS` bounded to leave headroom for Postgres and task processes).

5. **Runner Selection Without Docker-in-Docker**
   - Do not mount `/var/run/docker.sock` on shared or untrusted hosts.
   - When Docker-in-Docker (DinD) is unavailable, configure script tasks with the **Process** runner (`io.kestra.plugin.core.runner.Process`) or the **Kubernetes** runner (`io.kestra.plugin.kubernetes.runner.Kubernetes`) rather than failing on a missing Docker socket.
