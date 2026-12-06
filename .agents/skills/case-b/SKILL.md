---
name: case-b
description: Case B (Fast Ship) — Case D architectural/multi-file scope at blazing speed with ZERO back-and-forth grilling or plan-approval pauses. Silently harvests repo context, fills missing gaps, self-critiques internally, builds end-to-end, verifies with fresh output, and reports a Requirement Ledger plus Assumptions Made. Also invoked as /fast-ship.
disable-model-invocation: true
---

# case-b (Fast Ship — Autonomous, Zero Back-and-Forth)

Use `/case-b` (alias `/fast-ship`, or whenever the user says *"Case B"*, *"fast ship"*, *"just build it"*, *"blazing fast"*, *"no back and forth"*, or *"don't ask, ship it"*) for multi-file or architectural tasks where the user explicitly trades interactive grilling and approval pauses for **single-pass autonomous delivery**.

## Core Contract

- **ZERO clarifying questions. ZERO plan-approval pauses.** Do not ask the user to validate a plan or pick between reversible design options.
- **Never skip engineering quality.** Fast means cutting *human round-trips*, NOT cutting architecture, verification, or safety rails.
- **Never drop part of the ask silently.** Speed is not a license to narrow scope. Every requested item is either delivered or listed as not delivered, with the reason.

## 6-Step Single-Pass Execution Loop

### 1. Requirement Ledger (Before Anything Else)

List every item the user asked for as `R1..Rn` (each bullet, each proposal-table row, each "and also", each existing capability they expect to keep). Keep it in your working notes; it becomes the closeout checklist. If the request points at an existing `docs/features/<slug>/ORIGIN.md`, use its ledger instead.

### 2. Silent Context Harvest (Fill Missing Gaps From the Repo)

- Read `AGENTS.md`, `README.md`, `docs/GLOSSARY.md`, `docs/GOTCHAS.md`, and relevant `docs/adr/`.
- Use **CodeGraph** (`codegraph_explore` / `codegraph callers`) before `grep`/`find` to inspect neighboring implementations, existing utilities, data shapes, UI tokens, and test patterns.
- Match the codebase's existing conventions 1:1 so filled-in gaps feel native.

### 3. Internal 1-Shot Blueprint + Self-Red-Team (No Pause)

Form a tight internal plan (target files, data shapes, invariants, test seams, **how each R will be verified on its real surface**) and immediately sanity-check it:

- Does it obey `AGENTS.md` layer boundaries, the Ponytail YAGNI ladder, and `GOTCHAS.md`?
- Are illegal states prevented by types (`sealed` classes, discriminated unions, schemas)?
- What edge cases or indirect callers (`codegraph callers`) could break?
- If it replaces an existing subsystem, does every existing capability carry over?
- **Only stop at an irreversible one-way door** not already authorized: destructive production data/schema drop, irreversible financial/billing side effects, paid external API spend, or a heavy unapproved third-party dependency when an existing/stdlib option works.

### 4. Build End-to-End (Minimal Surgical Edits)

- Implement across all required files in one unbroken pass.
- Follow `deprecated/` snapshot rules for replaced UI and keep root/docs tidy per `MARKDOWN_RULES.md`.
- Write targeted tests at public seams (property-based invariants for math/state/parsing logic when a harness exists).
- Strip AI boilerplate, dead guards, and narrating comments (`/unslop` mindset).

### 5. Fresh Verification & Blast-Radius Check

- Run all allowed checks (`lint`, `typecheck`, `tests`, `build`, and `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` when relevant).
- If a check fails, stop speculative edits, diagnose the root cause, apply the smallest fix, and re-verify.
- Check at least one nearby caller for regressions. Update affected docs in the same pass.
- **Two-strike blocker rule:** report a verification blocker at most once; on the second encounter, build or propose the unblock (script, harness, isolated instance) instead of restating it.

### 6. Transparent Closeout Report (10-Second User Audit)

1. **What changed:** concise summary plus exact modified/created files.
2. **Requirement Ledger:** every `R` with `Done (proof level)` or `Not done (reason)`. Proof levels: `Source changed`, `Automated checks pass`, `Runtime verified`.
3. **Assumptions Made:** every gap you filled in (one bullet per decision, noting how easy it is to flip).
4. **Literal Verification Output:** fresh command results (or `BLOCKED`).
5. **`Could not verify`:** anything unexecuted plus the exact manual check steps.
6. **Suggested Commit Message:** strictly **Conventional Commits v1.0.0**. Still obey read-only git / NEVER RESTORE unless the user explicitly asked to commit or push.
