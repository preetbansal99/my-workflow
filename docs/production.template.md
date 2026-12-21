# Production Readiness & Release Checklist

> **Scope: Shipping & Production Repositories Only.**
> Do **NOT** use this template for small prototypes, experiments, or `<10k` LOC MVPs. Instantiate as `docs/production.md` only when shipping to production users or handling live traffic/data.
> Keep `Implemented`, `Verified`, `Deployed`, and `Production-Ready` as distinct claim states backed by raw evidence.

- **Service / Release:** `[PROJECT_NAME — vX.Y.Z / Release Name]`
- **Target Commit SHA:** `[git rev-parse HEAD]`
- **Environment:** `[production / staging]`
- **Release Owner:** `[Owner / Team]`
- **Last Updated:** `YYYY-MM-DD`

---

## 1. Launch Blockers
*Release is **NO-GO** while any row remains `Open`. Every blocker requires an owner and explicit resolution before deploy.*

| ID | Blocker | Impact | Owner | Status |
|----|---------|--------|-------|--------|
| `BLK-01` | `[e.g., Unverified DB migration rollback on staging]` | `[Data loss / downtime risk]` | `[Owner]` | `[Open / Resolved]` |

---

## 2. Measurable Pass Criteria
*All criteria must pass against the exact target commit SHA with raw command/metric evidence (no summary-only sign-offs).*

| Check / Metric | Target Threshold | Measured Value | Raw Evidence (Command / Run / SHA) |
|----------------|------------------|----------------|------------------------------------|
| Static checks (build, type-check, lint) | `0` errors | `[Measured]` | `[Command + exit code + SHA]` |
| Unit, integration & regression tests | `100%` pass (`0` skipped criticals) | `[Measured]` | `[Command + pass/fail count + SHA]` |
| E2E critical journeys + failure paths | `100%` pass | `[Measured]` | `[Command/suite + SHA]` |
| Error rate (5xx / unhandled exceptions) | `[e.g., < 0.1% over 15m soak]` | `[Measured]` | `[Dashboard / log query]` |
| Latency (`p95` / `p99` key endpoints) | `[e.g., p95 < 250ms, p99 < 600ms]` | `[Measured]` | `[Load test / APM link]` |
| Plan / resource quota headroom | `[e.g., < 75% DB, memory, rate limits]` | `[Measured]` | `[Usage check output]` |

---

## 3. Observability & Monitoring Checks
*Verify telemetry is live BEFORE shifting production traffic.*

- **Structured Logging:** `[Logs emitting request ID, user/tenant ID (redacted PII), status, and latency]`
- **Error Tracking:** `[Sentry / error sink receiving source-mapped errors for target release SHA]`
- **Health & Readiness Probes:** `[Endpoint URL(s), expected HTTP 200 payload, and probe interval]`
- **Alerting & On-Call Routing:** `[Active alerts for 5xx spike, latency breach, queue lag, and DB saturation -> channel/pager]`
- **Post-Deploy Observation Window:** `[e.g., Monitor dashboards and error logs for 30 minutes after rollout]`

---

## 4. Rollback Procedure & Tested Trigger

### Quantitative Rollback Triggers
Initiate immediate rollback if any trigger fires during the rollout/soak window:
- `[e.g., 5xx error rate > 1% for 3 consecutive minutes]`
- `[e.g., p95 latency > 2x baseline or > 1,000ms for 5 minutes]`
- `[e.g., Failed critical user journey (auth, checkout, data persistence) confirmed in live logs]`

### Step-by-Step Rollback Procedure
1. **Halt rollout / revert traffic:** `[Exact command or platform action to revert to previous known-good release SHA]`
2. **Database & schema compatibility:** `[Confirm N-1 app version runs safely against current DB schema; run down-migration ONLY if explicitly pre-verified and user-approved]`
3. **Verify recovery:** `[Confirm health check HTTP 200, error rate back below threshold, and live version SHA matches previous release]`

### Rollback Verification Record
- **Last Tested Date & SHA:** `[YYYY-MM-DD — tested SHA -> rolled back to SHA]`
- **Test Environment & Result:** `[e.g., Staging — completed in Xm Ys with zero dropped requests]`

---

## 5. Remaining Known Risks
*Non-blocking risks explicitly accepted for this release, with clear blast radius and follow-up ownership.*

| Risk | Blast Radius & Likelihood | Mitigation / Workaround | Owner | Target Resolution |
|------|---------------------------|-------------------------|-------|-------------------|
| `[e.g., Cold-start spike on first edge invocation]` | `[Low / affects first request after idle]` | `[Keep-warm cron or retry on client]` | `[Owner]` | `[YYYY-MM-DD / Next release]` |
