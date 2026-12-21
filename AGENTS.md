# AGENTS.md — Cross-Agent Project Guide

Canonical entry point for all coding agents (Antigravity, Claude Code, Codex CLI, Cursor, Windsurf, OpenCode).

## 1. Orientation Order
Read in order before planning or editing:
1. `AGENTS.md` (this file)
2. `PROJECT_BRAIN.md` (including its Feature & Coupling Index and Agreed Rules)
3. `.agents/handoffs/LATEST.md` (if present — verify `verified_commit_sha` matches `HEAD` before trusting)

## 2. Size-Tiered Memory Rule
Scale memory docs to repo size; never force 7 memory files on small repos:
- **`<10k` LOC:** `AGENTS.md` + `PROJECT_BRAIN.md`
- **`10k–100k` LOC:** add `docs/index.md`, `docs/adr/`, and ephemeral `.agents/handoffs/LATEST.md`
- **`100k+` LOC:** add nested package `AGENTS.md` + `docs/production.md`

## 3. Non-Negotiable Engineering Rules
- **Pre-Edit Task Brief:** State repo, branch, commit SHA, repro flow, expected behavior, acceptance checks (>=1 failure path), files affected, and invariants before touching code.
- **Repro Before Fixing:** Reproduce through the real entry point and prove root cause before editing.
- **Smallest Complete Diff:** Make the minimal root-cause change across the fewest files; reuse existing code and native/DB constraints.
- **Regression Tests:** Every bug fix requires an executable regression test (never maintain append-only bugsfixed.md graveyards).
- **Raw Evidence Only:** Cite exact commands, environment, commit SHA, raw pass/fail results, and `Not Run & Why` — never trust summaries or conflate Implemented, Verified, Deployed, and Production-Ready.
- **Separated Approval Gates:** `git commit`, `git push`, deploy, DB migrations, paid APIs, and live-data tests each require separate explicit user confirmation.

## 4. Rule Pointers
- **Gated Execution & Tracing:** `.agents/rules/loop-mode.md`
- **Minimalism & Simplicity:** `.agents/rules/ponytail.md`
- **Conditional Graph Lookup:** `.agents/rules/graphify.md`
