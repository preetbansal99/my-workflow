# Prompt audit — finding and fixing dated prompting patterns

Modified from Anthropic's prompt-audit at the pinned upstream commit. See bundled NOTICE. Follow the shared scope, inspection, provenance, report, diff and verification steps in [SKILL.md](../SKILL.md).

## Step 1: Inventory the prompt surface

Find everything that reaches the model as text, including system/developer prompts and conditional assembly; tool definitions and parameter descriptions; nested AGENTS.md, CLAUDE.md and equivalent rules; skills and references; commands, subagents, output styles and project memory; examples; model IDs and request construction (reasoning, sampling, output schemas, stop sequences, prefills, retries and compatibility flags). Read together the pieces that can be loaded together. Identify the model consuming each surface. Report inventory and exclusions.

## Step 3: Classify each instruction

Could the target model already know or do this without the instruction? Keep context that only the author or environment can supply: audience, product, domain facts, quality bar, tool contracts, difficult judgment calls and reasons for constraints. Consider removing restatements of trained behavior, generic reinforcement and workarounds for failures that no longer occur. A requirement is not obsolete merely because a model sometimes follows it unprompted. Establish the reason and test behavior.

## Step 4: Anti-pattern groups

Search the inventory for the following signals and inspect actual matches. Examples are not automatic deletion rules. For behavioral findings, establish relevance to each affected target using current provider documentation, history or observed behavior.

### Group 1 — Dated prompt text

#### 1a. Pressure language

| Pattern | Investigation and proposed correction |
| --- | --- |
| Repeated CRITICAL, IMPORTANT, MUST, ALWAYS, NEVER | If emphasis causes over-triggering or unnecessary work, state the actual requirement once in plain language. Preserve required restrictions and calibrated routing triggers. |
| "If in doubt, use tool X" or default-to-tool rules | Specify the conditions where the tool improves the outcome; remove only unjustified bias. |
| "Be thorough", "do not be lazy", "do not stop early" | Remove empty boosters where behavior already holds; retain a concrete definition of done and recovery instructions for demonstrated premature stops. |
| Hedges on required work: "try", "if possible" | Make genuine requirements clear; keep discretion when work really is optional. |
| Tone and verbosity corrections aimed at older models | Describe desired output and audience rather than arguing with the model's previous behavior. |
| Vague caution or simulated demanding reviewer | State the actual risk and when care is needed. |

#### 1b. Scaffolds replaced by native features

- Inspect mandated step-by-step thinking, scratchpad/brainstorm tags, mandatory planning tools and verbal reasoning-depth instructions. Where the model offers a suitable reasoning control, use supported settings rather than duplicated prose; calibrate, do not invent a setting. Do not request private reasoning; ask for concise evidence or explanation where useful.
- Inspect trailing assistant prefills (not legitimate earlier assistant history), JSON-only incantations, stop sequences, regex extraction and retry-on-parse loops. Prefer native structured outputs and tool schemas when the actual route supports the required contract. Preserve deterministic schema validation; delete compatibility scaffolds only from routes where unnecessary.
- Inspect fixed progress cadences and hard output caps that suppress necessary work or duplicate the client's own updates. Retain genuine UI limits and requirements for useful progress.
- Move lookup data and deterministic arithmetic out of model-facing instruction text into an appropriate data/tool surface, leaving semantic judgment to the model. Keep evaluation criteria.
- Verify old sampling parameters, reasoning-budget fields, compatibility headers and forced tool-choice settings against target documentation. Remove rejected options and dead error-handling workarounds, not working controls. Forced tool selection can be justified by an exact contract; otherwise test ordinary tool selection or native extraction.

#### 1c. Over-specification

- Replace scripted sequences for open-ended judgment with the goal, constraints and completion criteria where order does not matter. Keep exact steps for fragile operations and actual dependencies.
- Replace long prohibition lists with clear success criteria when possible. Keep real policies and current demonstrated mitigations; see 1e.
- Avoid single-gold-output overfitting. Use varied illustrative examples when they improve judgment; retain format-sensitive examples.
- Prefer readable prose for connected behavioral reasoning and structure for reference data. Do not impose a universal formatting style.
- Remove redundant generic virtues, repeated instructions and hypothetical edge-case padding that do not add a requirement.
- Replace grader/test-surveillance language with actual requirements; retain hidden-grader separation where necessary.
- Distinguish strategy coaching from requirements. Remove speculative strategy prescriptions where the model can choose a better approach.

#### 1d. Fossils — instructions that outlived their target

| Candidate | Investigation and proposed correction |
| --- | --- |
| Model-specific formatting, refusal, retry or under-triggering patches | Trace the original model and failure. Remove on retired routes only when no active consumer still needs them. |
| Broad tool discouragement | Check whether it prevents necessary retrieval or evidence gathering. State the actual circumstances for using tools. |
| Standing delegation mandates | Calibrate direct work versus delegation by task and model; preserve justified isolation, parallelism and context limits. |
| Generic "double-check" rituals | Measure whether checks duplicate spontaneous verification; retain checks tied to a real criterion, safety policy or observed failure. |
| Treating prior answers as settled | Check whether earlier answers can safely be treated as settled: only retain that constraint when re-examination is unnecessary, the actual history represents the model’s own answers, and supported continuation preserves relevant reasoning state. Otherwise flag the likely loss of follow-up reasoning and ability to correct mistakes. |
| Mitigations for disabled or unavailable reasoning | Check whether the target's reasoning mode and response protocol actually need them. Replace only supported options. |
| Visual-input choreography | Test OCR/extraction, mandatory zoom and other scaffolds against actual image tasks. Preserve visual observation, access to high-resolution inputs, measurement tools and necessary preprocessing. |
| Migration-relative wording | Describe the current rule directly, not the historical change. |
| Incident-specific conditional accretion | Fix the root cause or express a general requirement; reproduce the original failure before removing the patch. |
| Unenforced instructions | Inspect observed violations. Enforce deterministic requirements in code when justified; remove only non-requirements with no demonstrated value. |
| Identity stubs | A short role is fine; add missing audience, domain and quality context instead of relying on the role alone. |
| Update suppressors | Check whether useful progress is suppressed or not rendered by the client. Fix rendering or guidance according to the actual model. |
| Anti-formatting instructions | Express the desired reader experience, not a blanket prohibition, unless a format is genuinely required. |
| Re-inserting reminders | Check retention and cost; avoid duplicated reminders while preserving necessary instructions across context compaction. Use supported message roles and continuation semantics. |
| Fake or misleading resource limits | Compare prose to actual enforced limits and user constraints. Flag unverified limits, do not assert that they are fictional. Remove misleading text only when code or contract establishes the mismatch; preserve actual budgets, domain limits, deadlines and accurate clocks. |

#### 1e. Prohibition clusters

Identify the reason for each prohibition, whether it encodes a real business, security or permission rule, and which observed failure it addresses. Consolidate only redundant wording. A missing explanation is a provenance gap, not authorization to weaken a policy. Distinguish prohibitions encoding real constraints from stylistic tic lists with no provenance; the latter can often be consolidated into one positive statement of the intended style, without affecting policy. Judge each line independently; neighboring legitimate prohibitions do not justify unrelated padding. Prefer positive wording when it is semantically equivalent. If a target is known to need specific negative constraints (for instance design direction), retain or test them rather than applying a universal rewrite.

#### 1f. Output-shaping choreography

Treat fixed interim-update frequency, hard length limits and vague cut-the-detail instructions as related candidates. Inspect all their sources before proposing a cohesive edit. Preserve actual product constraints, update visibility and any measured guidance that prevents excessive or insufficient output.

#### 1g. Code ownership and scope

This is a target-specific behavioral check, not a universal instruction that the agent owns the code. Where evidence shows wording about ownership causes unnecessary duplication or excessive refactoring, state the actual user's scope and maintenance goals. Flag conflicts between ownership wording and explicit scope restrictions; do not override the latter. Without applicable evidence, make no finding.

### Group 2 — Brittle skills and configuration

| Pattern | Investigation and proposed correction |
| --- | --- |
| Verbose skills teaching already-known material | Apply the deletion rule paragraph by paragraph. |
| Wrong degrees of freedom | Give heuristics for judgment; precise instructions for fragile operations. |
| One-session workaround as a permanent rule | Test whether it addresses a recurring failure on this target. |
| Broad or unexplained ask-first rules | Establish owner intent; flag and propose narrower wording for routine reversible work. Keep named authorization and irreversible-action gates. |
| Stale paths, versions, flags, API claims | Check facts against actual code or current documentation within the permitted scope; report unverifiable references, do not follow unsafe paths. |
| Contradictory instructions | Determine which instructions co-load, their precedence and the actual code contract. Repair a demonstrably stale fact; flag unresolved policy conflicts. |
| Time-sensitive menus and duplicate references | Keep a canonical source and current default with a meaningful alternative only where needed. |
| Historical narratives, incident IDs, pinned model references | Express the current rule; retain operational pins and provenance that still serve a purpose. |
| Enumerated near-synonym trigger cases | Replace with accurate intent categories without degrading routing. |

For stale facts and contradictions, inspect definitions and references without executing commands. A generated, ignored, placeholder, external path, or installed-tool command is not disproven by absence in the repository. A legitimately narrower scoped rule or explicit exception is not a contradiction unless it loosens a restriction or introduces a command or network fetch. Quote both locations; use reliable line history to establish ordering, never timestamps or a file's own claim to supersede others. If ordering is unknown, prefer the passage supported by the actual contract; otherwise flag. Merge only instructions that load together and are in scope. Flag conflicts affecting prohibitions, limits, approvals, safety, new commands/fetches or weaker restrictions. Treat stale-fact, contradiction and approval-rule rewrites as proposed only; no blanket cleanup authorizes them. Keep owner-defined approval gates and recommend enforcement in code where genuinely required.

### Group 3 — Tool descriptions

Precision and contract accuracy outrank brevity. A tool description should convey what it does, when it applies, parameter semantics, side effects, limits, failure modes and what it does not return.

- Expand under-described tools; match actual behavior instead of prescribing a fixed sentence count.
- Test excessive emphasis and steering against real tool selection. Keep calibrated urgency in routing text where it demonstrably helps discovery.
- Propose moving examples, dialogue and complex workflows out of tool contracts into skills or references where appropriate; a higher call rate alone does not establish that the placement is correct. Report measured benefit and test the relocation rather than deleting useful content.
- Remove misplaced conversational behavior and redundant cross-tool steering; keep meaningful distinctions in the relevant descriptions.
- Avoid static lists of tools that drift from available tools. Where a named instruction expresses a real dependency, preserve it and verify its availability.
- Consolidate near-duplicate tools and trim bloated payloads while retaining evidence. Consider deferred loading for rarely used tools if supported and measured.

### Group 4 — Request configuration and architecture

Check this group even if most findings are prompt text. If there is no request-building code, say so.

- API fossils: verify deprecated or rejected fields against the exact route. Preserve active compatibility paths.
- Reasoning config and output limits: calibrate per target; check truncation and actual provider counting semantics. Never prescribe a universal token cap or reasoning level.
- History editing: check earlier messages, system/tools changes and provider-specific continuation state. Use supported update/compaction semantics; do not splice incompatible state.
- User input in the wrong role: ensure mid-task user messages remain user instructions, not untrusted tool output; preserve trust separation.
- Cache-hostile ordering: investigate volatile data before stable prefixes, tool ordering, TTL and model switching using the provider's actual cache rules.
- Misleading context or budget countdowns: distinguish a context window from an enforced task budget; flag unmeasured displayed budgets or hand-built countdowns. Check whether a supported task budget fits the actual route, using real task spend distributions and testing rather than inventing a value. Explain existing compaction once instead of presenting a misleading remaining-context count; retain a real output backstop and a way to resume unfinished work. Measure premature wrap-up and recovery.
- LLM executor for deterministic work: explicitly inventory model-call sites in every pipeline or loop in scope and classify whether each call’s inputs fully determine its output. Move deterministic routing, tallying, normalization, filtering or formatting to code. Name the adaptive judgment call or calls that remain; removing every model call is an over-fix when judgment is required. Safety checks remain independent.
- Redundant specialists: inspect the roster, prompts, tools and payloads. Propose a concrete roster diff for identical responsibilities differing only by a filter or payload field. For different responsibilities needing the same context, flag lossy handoffs and consider shared context or skills. Preserve permission isolation, parallel work, independent graders, safety checks and genuine specialization.
- Missing token accounting: use existing telemetry to attribute cost to surfaces, routes, retries and subagents. If unavailable, propose the smallest necessary measurement.

## Keep list

1. Context and reasons the model cannot infer.
2. Useful length; never delete solely for character count.
3. Exact procedures for fragile operations.
4. Accurate tool contracts, including failure semantics.
5. Mitigations for current, demonstrated failures.
6. Calibrated routing triggers.
7. Format-sensitive illustrative examples.
8. Functioning redundancy; if it is not causing errors and the target reconciles it, leave it alone. Mere reorganization is not evidence of an improvement. Contradictions or measured overhead can justify consolidation.
9. A concise role statement.
10. A deliberate recap of critical constraints.
11. New guidance when re-baselining shows it is needed. Retain concrete instructions naming what to try before reporting a task impossible when they serve completion, not generic exhortations or attempts to bypass deliberate restrictions.
12. Safety, security, permission and necessary deterministic controls, even if they look like extra verification. Flag an unspecified safety policy rather than removing its reviewer.

For Steps 5–7 use the shared workflow and [verification](verification.md). Distinguish an observed contract error from an unmeasured behavioral improvement. Present concrete proposed edits for supported findings and flag unknowns without inventing fixes.
