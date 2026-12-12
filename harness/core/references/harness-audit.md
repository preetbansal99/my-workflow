# Harness audit — finding harness code written for older models

Modified from Anthropic's harness-audit at the pinned upstream commit. See bundled NOTICE. Follow the shared scope, inspection, provenance, report, diff and verification steps in [SKILL.md](../SKILL.md).

## Step 1: Inventory the harness

Trace the actual execution loop and every route from admission to completion and recovery. Include:

- Loop controls: step, turn, tool-call, time, cost and token limits; stop reasons, interrupted or empty responses, invalid outputs, refusals and provider errors.
- Tool preconditions, permissions, descriptions, results, errors, truncation, pagination, loading and invocation.
- Context handling: history, summaries, context reset/rotation, continuation state, remaining-context counters.
- Subagents, specialist routing, parallel/sequential execution, verification stages and handoffs; their prompts, tools, inputs and outputs.
- Injected text, reminders, diagnostics, progress updates, timestamps and elapsed-time signals.
- Request construction: models, reasoning and sampling settings, budgets, schemas, cache, streaming, retries, fallbacks and timeouts at each layer.
- Session start, resume, restore, compaction and cleanup; state and side effects that may be repeated.

Record existing measurements: calls, tokens, latency, success, failures, retries, timeouts, truncation, capped runs and subagent use. Summarize actual sanitized trajectories, especially repeated steps, reviewer vetoes, lost handoffs and ignored tool errors. Attribute each transcript observation to the run’s model and report sample size and occurrence counts. Tie symptoms to actual harness code or contracts; an agent’s account of tool behavior is evidence of confusion, not proof of what the tool does. A single uncorroborated transcript symptom is low-confidence; repeated or independently corroborated symptoms can support a text rewrite at medium confidence, not removal of a protected component. State missing evidence instead of making up observations.

## Step 3: Classify each component

Could the model already know or do this on its own? Keep the upstream four-class distinction:

1. **Guards the target model can supply itself.** Planning aids, duplicate judgment checks and steering for behavior the model already exhibits. Candidates for removal only when evidence and evaluation support it.
2. **Per-model behavior settings.** Delegation, verification, progress, autonomy, tool triggers and batching. Recalibrate against the target; do not remove the whole mechanism by default. When evidence cannot establish a direction, measure.
3. **Measured values.** Reasoning effort, output limits, caps, timeouts, budgets, compaction thresholds, concurrency and rate limits. Retain values with current evidence; otherwise measure. Do not prescribe invented numbers. A rejected setting can justify a minimal re-set; the compaction and displayed-budget exceptions below are the other documented-default cases. Do not change unrelated accepted numerical settings. Distinguish a correction from an unmeasured optimization.
4. **Facts and capabilities the model cannot provide.** Permissions, state, time, UI and rendering facts, actual resource constraints, completion paths and staleness checks. Retain them.

A single mechanism may combine classes; separate its independent responsibilities. Review [Prompt Group 4](prompt-audit.md#group-4--request-configuration-and-architecture) as part of this audit. Report a shared issue once.

## Step 4: Anti-pattern groups

### H1 — Guards the target no longer needs

| Pattern | Investigation and proposed correction |
| --- | --- |
| Mandatory read-before-edit gates | Check whether a model can judge when reading is necessary. Remove redundant reads only if evaluation supports it; preserve actual file staleness, concurrency and permission checks. Keep descriptions truthful. |
| Required plan, think or todo tools | Let the model plan using its supported capabilities if mandatory calls add overhead. Keep state or task lists required by UI, coordination or recovery. |
| Context resets, fixed sprints and rotation | Check loss of state and repeated planning. Prefer supported continuous context or compaction when it improves results. Preserve isolation or lifecycle constraints. |
| Fixed sequence of calls for open-ended work | Let the model choose appropriate steps and tools where order is genuinely flexible. Keep deterministic mechanics, required dependencies, permission boundaries, resource constraints, explicit human decisions and regulated workflows. Do not confuse cost-based model routing or safety classification with a needless fixed workflow. |
| Reviewer, advisor or specialist on every step | Identify what defects each review catches and whether the same context and model capabilities already suffice. Test targeted verification or a final review instead of mandatory intermediate reviews. Separate safety, business policy and completion checks from quality rituals. Keep actual safety controls; flag an undefined safety policy and do not remove a mixed reviewer while that flag is unresolved. Measure final quality review separately from intermediate rituals. |
| Multiple specialist loops and redundant handoffs | Inspect repeated context, cold starts, serial dependencies and information loss. Consider a shared loop with domain skills and deferred tools, or merge overlapping specialists. Retain actual independent context, permissions, parallel work, model specialization and distinct responsibilities. Measure each change and cover production chains. |
| Every tool loaded, large prefetch and repeated diagnostics | Load context and tools as needed when supported; consolidate overlapping tools or clarify distinctions. Keep small facts most turns require. Measure context, cost and retrieval success. |
| Many narrow tools | Flag avoidable restrictions on expressive actions; consider a general interface inside existing security boundaries. Retain tools needed for permissions, UI or contracts. Do not expand privileges. |

### H2 — Per-model settings

Find the old target and reason, then consult actual behavior and provider documentation. If direction is unknown, record a measurement finding.

- **Delegation:** inspect mandatory and prohibited delegation, spawn limits, and every worker loop. Use task-appropriate specialization, concurrency and context isolation. Treat spawn ceilings as measured values, not prose directives.
- **Verification:** distinguish unconditional review rituals from explicit completion criteria, deterministic tests and safety controls. Measure the actual defects caught, not just cost. Retain useful independent review.
- **Progress:** preserve what the user can see and how results render; calibrate timing and style on the actual client. Fix missing rendering rather than adding repeated prompts.
- **Autonomy:** inspect premature stops and uncontrolled work. Provide genuine completion and recovery criteria. Preserve permission and irreversible-action boundaries; flag overly broad owner-defined gates rather than deleting them.
- **Tool triggers and batching:** calibrate literal triggers and batching reminders; inspect actual multi-call behavior and data dependencies. Do not force parallelism where sequencing matters.

### H3 — Mechanics that break on newer models

| Pattern | Investigation and proposed correction |
| --- | --- |
| Old step/turn/time caps and request timeouts | Measure steps and call durations on the target, naming each client, gateway and job layer. Distinguish capped and timed-out work from successful completion. Consider supported streaming for long calls; flag idle timers that ignore progress. Keep actual budget backstops. |
| Reasoning effort inherited from another model | Same labels can mean different computation. Compare effort/settings using cost per completed task and task quality; account for cache behavior when settings change. |
| Output cap or context threshold sized for another tokenizer/mode | Measure truncation and compaction; check how the route counts reasoning and output. A maximum is a backstop, not a desired answer length. |
| Dropping partial reasoning or unsupported thinking settings | Follow current continuation and settings contracts. Do not assume one provider's representation works on another. Repair rejected configuration, not reasoning capability. |
| Rewriting earlier messages, system/tools or continuation state | Check whether the provider binds reasoning/tool state to earlier history. Use supported append/update/compaction semantics. A fresh request from a summary is distinct from splicing incompatible state. |
| Remaining-context countdowns while compaction exists | Investigate premature wrap-up; explain actual compaction and remove misleading countdowns where safe. Distinguish an enforced task budget from context size. |
| Task and subagent budgets that starve work | Measure stopped/relaunched workers, budget exhaustion and actual task costs. Size from data; preserve hard caps, support continuation and count retained history where the provider requires it. If an unenforced displayed budget is below an actual documented provider minimum, with confirmed absence of a current measurement (not unavailable provenance), consider re-setting that display to the documented minimum only when no enforced cap, dependent setting or policy conflicts. Otherwise flag or measure. Do not invent a minimum or assume an unenforced budget is harmless. |
| Repeated harness-written reminders in tool results | Separate retrieved/untrusted data from trusted guidance; use supported instruction/message roles. Preserve trust delimiters and useful context; avoid rewriting old history. |
| Re-extracting an already-made decision | Reuse the existing structured decision or tool call when equivalent; remove redundant full-context extraction and its retries only where all affected routes support the contract. |
| Fire-then-poll and promised notifications that never arrive | Use an actual wait, completion callback or event mechanism supported by the environment. Preserve receipt recovery and avoid duplicate execution. |
| Misleading denial wording | Say what was blocked and why; mention alternatives only if policy explicitly permits them, and approval only if available. Do not change the underlying guard or forbidden outcome. |
| Security depending only on model compliance | Use structural permission boundaries and secret isolation where required; preserve the behavioral layer. Report exposures without opening or quoting secrets. |

### H4 — Provider-independent problems

| Pattern | Investigation and proposed correction |
| --- | --- |
| Cache-breaking ordering, timestamps, IDs, changing tools, inappropriate TTL or switching models | Verify actual cache semantics. Stabilize reusable content where possible, put changing data in appropriate positions and measure cache hits. Keep necessary per-run facts; use compatible continuation state when switching routes. |
| Silent truncation or success-shaped errors | Mark truncation, provide access to the rest of the result, preserve actionable error semantics and explicit empty results, rate limits and recovery paths. |
| Per-line output overhead | Trim redundant absolute paths, colors, progress bars or line decorations if not required by the task; retain line references and useful evidence. |
| Parsing model text as tool calls | Prefer supported native tool schemas where equivalent. Preserve final structured output contracts, deterministic validation and necessary adapters on remaining routes. |
| Premature or repeated compaction | Check actual context window, fixed prompt overhead, documented defaults and measurements. Keep compaction; if a token-counted trigger is below an applicable documented provider default, provenance confirms no current measurement, the target context window has adequate headroom, and prompts at that size do not incur higher per-token pricing, re-set only that trigger (omit the override when omission restores the default). Verify the actual context window; never change the window constant to force a desired threshold. Report and test dependent countdown changes together. Otherwise measure. Evaluate summary loss, compactions per task and cost. |
| Empty final response accepted as success | Check whether a valid result already arrived through a tool. If observed or documented, fix the cause and distinguish empty replies from completion; recover through existing mechanisms. Without evidence, flag rather than invent a new gate. |
| Prompt/tool contract contradicts actual behavior | Fix stale descriptions or expose relevant events; preserve policy and flag unresolved contradictions. Do not rewrite an unenforced prohibition into permission. |
| Non-idempotent startup/resume/compaction | Reuse existing state and durable receipts; make repeat operations harmless. Preserve meaningful telemetry and deliberate context restoration; avoid repeated charges, publication, duplicated rows or overwritten user work. |

### Worth adding — only for a demonstrated gap

- **Broken-task/environment reporting:** where unattended runs have no escalation path, use an existing reporting channel or the smallest necessary mechanism. Include actionable, redacted evidence, group duplicate reports, and make acknowledgment truthful about whether a human can respond during the run.
- **Date:** supply an accurate date or derived dated fact when the task needs it and tools/context do not already provide it.
- **Elapsed time:** where long runs have a genuine latency target and lack useful time context, measure whether accurate elapsed-time information helps. Keep clocks consistent across workers, use supported message placement, preserve enforced limits and watch premature stopping. Never invent a budget.

## Keep list

1. Facts and capabilities the model cannot provide itself (class 4).
2. Deterministic tests and validators, authorization, security, permission and safety layers.
3. Per-model settings as mechanisms; recalibrate rather than deleting wholesale.
4. Values measured successfully on the current target (class 3).
5. Checks of written task completion criteria and required independent graders.
6. Exact procedures for fragile operations and actual dependencies.
7. Components with demonstrated current benefit, even if they match a candidate pattern.

Preserve image-dependent observation and actual delivery verification. For paid or externally visible work, preserve idempotency, recover existing artifacts and distinguish transient technical failure from a bad result. Unresolved uncertainty goes through existing bounded recovery and handoff, not silent termination or an unnecessary new paid submission.

For Steps 5–7 use the shared workflow and [verification](verification.md). Include the model limitation each component assumes and its original target or failure. Label mechanical changes separately from behavioral ones, and report findings once even when groups overlap.
