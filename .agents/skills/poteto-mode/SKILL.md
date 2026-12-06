---
name: poteto-mode
description: Goal-driven engineering playbook router adapted from Lauren Tan (@poteto) pstack (MIT). Matches a high-level goal to a strict verification-first playbook (feature, bug-fix, perf-issue, investigation, eval) while honoring Radhofan's Case A/B/C/D sizing, CodeGraph-first navigation, and strict read-only git boundaries.
disable-model-invocation: true
---

# poteto-mode

High-rigor execution mode inspired by Lauren Tan's `pstack`. You give a clear **goal** and **how success is measured**; `poteto-mode` picks the right playbook, converts it into an explicit verifiable checklist, delegates cleanly, and refuses to call anything done until proven on a real user surface.

## Non-Negotiable Radhofan Overrides

`AGENTS.md` ALWAYS wins over upstream `pstack` conventions:
- **Strict Read-Only Git:** NEVER run git writes (`git add`, `git commit`, `git push`, `git checkout`, `git restore`, `git reset`, worktrees). Omit all upstream `shipping.md` / stacked-PR git mutations. If the user explicitly asks to commit/push, strictly follow **Conventional Commits v1.0.0**.
- **CodeGraph First:** Use `codegraph_explore` / `codegraph explore` before `grep`/`find` whenever `.codegraph/` exists.
- **Respect Case D vs. Case B Gate:** If the task is Case D (`Architectural`: >3 files, unnamed files, schema/API/breaking change), follow Step 0 (`ORIGIN.md`) through spec/plan and stop for user approval before editing implementation code — **unless** the user explicitly opted into **Case B** (`"Case B"`, `/case-b`, `/fast-ship`, `"just build it"`, `"no back and forth"`), in which case build a Requirement Ledger, harvest context silently, fill missing gaps, self-red-team internally, execute end-to-end without pausing (except on irreversible destructive/financial/dependency one-way doors), and report every requirement + `Assumptions Made`.

## Step 1: In Your Own Words (Mandatory Opening)

Before touching code, restate in 3–5 tight lines:
1. **Goal & smallest viable change** (what changes and what explicitly does NOT).
2. **Selected playbook** from the table below.
3. **Proof condition** (exact command, test, or runtime check that will prove it works).

## Step 2: Select & Execute the Playbook

| Playbook | Trigger | Checklist Sequence |
|---|---|---|
| **`feature`** | New behavior or subsystem | 1. Size Case A/C vs Case D -> 2. `/architect` (boundaries, types, seams; `/arena` if design is contested) -> 3. Case D `ORIGIN.md` + spec/plan + traceability gate + red-team approval -> 4. Vertical-slice `/tdd` + `property-based-testing` -> 5. `/unslop` -> 6. `/blast-radius` + `/interrogate` + `security-sast-fix` + `dynamic-verify` -> 7. Paste literal proof & `Could not verify` |
| **`bug-fix`** | Broken behavior or regression | 1. `/why` (read-only history if context unclear) -> 2. `diagnosing-bugs` / `systematic-debugging`: build tight red-capable repro first (NO theory before red!) -> 3. Minimize repro & trace root cause -> 4. Write failing regression test at real seam -> 5. Minimal surgical fix (zero bandaids) -> 6. Verify test turns green + original un-minimized repro passes + check nearby regression |
| **`perf-issue`** | Slow query, lag, high memory, ML latency | 1. Capture reproducible baseline using `benchmark-checklist` -> 2. Profile / measure bottleneck (never guess) -> 3. Apply cheapest fix on perf ladder (*don't do it -> do it less -> do it later -> do it faster*) -> 4. Prove output equivalence -> 5. Re-measure apples-to-apples and report full distribution (`p50`/`p95`/spread) |
| **`investigation`** | Read-only research or architecture question | 1. CodeGraph explore + `/how` (or `/how --critique`) + `/why` -> 2. Zero file edits -> 3. Deliver cited mental model, concrete findings, and ranked next options |
| **`eval`** | Comparing approaches, prompts, or ML models | 1. Define blind rubric & test fixtures first -> 2. Run `/arena` (or controlled A/B eval script with fixed seeds) -> 3. Vet metrics with `benchmark-checklist` -> 4. Present scorecard and recommendation |

## Step 3: Trust Pyramid Closeout

Before finishing any non-trivial run:
- Ask: *"Did we hit a trap that could be pushed UP the Trust Pyramid?"* (Better type, linter rule, assertion, or property test > adding a prose line to `AGENTS.md`.)
- If a trap happened twice or needs durable memory, propose a crisp bullet for `docs/GOTCHAS.md` (or run `/meditate` to promote old prose into deterministic checks).
