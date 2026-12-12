# Overlay: Sandbox & Execution Isolation

Defense-in-depth runtime isolation for untrusted agent code execution, terminal commands, and browser automation—preventing container escapes, credential theft, DNS exfiltration, and persistent instruction tampering.

---

## 1. Sandbox Runtime Decision Matrix

**Never** execute LLM-generated Python, bash, or browser scripts in standard `runc` Docker containers sharing the host kernel with production orchestrators or secrets.

| Runtime | Isolation Boundary | Minimum / Reference Version | Best Fit | Key Trade-off |
|---|---|---|---|---|
| **Firecracker (E2B / self-hosted microVM)** | Hardware-virtualized microVM (KVM) with dedicated guest kernel per sandbox | E2B Enterprise / Firecracker v1.7+ | Arbitrary untrusted code execution, multi-tenant SaaS sandboxes, sub-150ms snapshot restore | Requires bare-metal or nested-virt KVM nodes |
| **Kata Containers** | Lightweight VM-backed Kubernetes Pods (Cloud Hypervisor / Firecracker) | **`v4.3.0+`** | Enterprise K8s clusters requiring VM-level isolation inside standard Pod scheduling (`RuntimeClass: kata-clh`) | Requires KVM-capable worker nodes; slightly higher memory footprint per pod |
| **gVisor (`runsc`)** | User-space Go kernel intercepting Linux syscalls | **`release-20261130.0+`** | Managed cloud K8s (EKS/GKE/AKS) **without** nested virtualization (`RuntimeClass: gvisor`) | Slight syscall latency overhead on heavy I/O builds |
| **Modal `OutboundPolicy`** | Serverless micro-container + declarative network CIDR/domain egress policy | Modal Sandbox API (`block_all` + allowlist) | Ephemeral bursty Python/GPU data-science jobs outside internal K8s | SaaS/cloud dependency; verify BAA/SOC 2 residency |
| **Steel / Playwright Browser** | Non-root user + custom seccomp + per-session isolated browser context | Steel / Playwright (`--user pwuser`) | Authenticated web workflows, scraping, UI verification | High RAM/CPU per browser tab; strict anti-SSRF proxy required |

### Steel / Playwright Non-Negotiable Browser Rules
- Always run browser containers as non-root **`--user pwuser`** with a **custom seccomp profile** (or `RuntimeClass: gvisor` / `kata-clh`).
- **NEVER** set `IN_DOCKER=true` (or pass `--no-sandbox` / `--disable-site-isolation-trials`) to make Chromium launch in containers—disabling Chromium site isolation and renderer sandboxing exposes cross-origin session cookies and turns renderer bugs into full sandbox RCE. Instead, grant minimal user-namespace / seccomp support safely or run inside a Kata/gVisor pod.

---

## 2. Mandatory Sandbox Security Invariants

### 1. Egress Proxy Credential Injection (Zero Secrets in Env Vars)
- Sandbox pods receive **ZERO** API keys, OAuth tokens, cloud IAM keys, or database passwords in `env`, `ConfigMap`s, or mounted files.
- Route 100% of sandbox outbound HTTP(S) through an authenticating egress proxy (`HTTP_PROXY` / `HTTPS_PROXY` -> `agent-egress-proxy:3128`).
- The egress proxy verifies the sandbox workload's SPIFFE SVID / pod identity and injects short-lived credentials into outbound `Authorization` headers *only* for explicitly allowlisted `(sandbox_template, destination_host, path_prefix)` tuples. Prompt-injected code running inside the sandbox can never `env` or `cat /proc/self/environ` to steal tokens.

### 2. Block Port 53 DNS Exfiltration
- Attackers bypass HTTP allowlists by encoding secrets into DNS subdomains (`<hex_secret>.exfil.attacker.example`).
- `NetworkPolicy` MUST **deny all outbound UDP/TCP port `53` and DoT `853`** directly from sandbox pods.
- Sandboxes resolve external hostnames exclusively via the `agent-egress-proxy` HTTP `CONNECT` tunnel (which performs DNS resolution outside the sandbox against an approved domain allowlist).

### 3. Block Host Socket, SSH & Kubernetes API Access
- **Hard-ban** hostPath mounts for `/var/run/docker.sock`, `/run/containerd/containerd.sock`, `~/.ssh`, `/proc`, `/sys`, and node metadata endpoints (`169.254.169.254`).
- Set **`automountServiceAccountToken: false`** on every sandbox Pod and ServiceAccount so compromised code cannot query the Kubernetes API server.

### 4. Read-Only Agent Config & Root Filesystem
- Set `readOnlyRootFilesystem: true`, `allowPrivilegeEscalation: false`, `runAsNonRoot: true`, and `capabilities.drop: ["ALL"]`.
- Mount `AGENTS.md`, `CLAUDE.md`, system prompt policies, and MCP tool manifests as **`readOnly: true`** so code execution cannot persistently poison future agent turns.
- Provide a size-bounded `emptyDir` for `/tmp` / `/workspace` (`sizeLimit: 1Gi`) mounted `noexec` where appropriate or wiped immediately on sandbox termination.

---

## 3. Kubernetes `agent-sandbox` Deployment Pattern

Use `overlays/sandbox-isolation/k8s-agent-sandbox.yaml` based on **`kubernetes-sigs/agent-sandbox`**:
- **`SandboxTemplate`**: Defines the hardened `gvisor` / `kata-clh` runtime, zero-secret environment, read-only config mounts, and `automountServiceAccountToken: false`.
- **`SandboxWarmPool`**: Maintains warm standby sandboxes for sub-second agent tool startup without sacrificing VM/gVisor isolation.
- **`NetworkPolicy`**: Default-deny all ingress and egress; allows ingress **only** from `sandbox-router` and egress **only** to `agent-egress-proxy:3128` (blocking port `53` and metadata IPs).

---

## 4. Required Environment Variables

```env
SANDBOX_RUNTIME_CLASS=gvisor
SANDBOX_NAMESPACE=agent-sandboxes
SANDBOX_ROUTER_URL=http://sandbox-router.agent-sandboxes.svc.cluster.local:8080
SANDBOX_EGRESS_PROXY_URL=http://agent-egress-proxy.agent-platform.svc.cluster.local:3128
SANDBOX_WARM_POOL_SIZE=5
SANDBOX_MAX_EXEC_SECONDS=120
BROWSER_SANDBOX_USER=pwuser
BROWSER_DISABLE_SITE_ISOLATION=false
```
