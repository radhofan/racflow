---
name: fast-ship
description: Execute Case D (Autonomous Fast-Track) — Case C architectural/multi-file scope at blazing speed with ZERO back-and-forth grilling or plan-approval pauses. Silently harvests repo context, fills missing gaps intelligently, self-critiques internally, builds end-to-end, verifies with fresh output, and reports Assumptions Made.
---

# fast-ship (Case D — Autonomous Fast-Track)

Use `/fast-ship` (or whenever the user says *"Case D"*, *"just build it"*, *"blazing fast"*, *"no back and forth"*, or *"don't ask, ship it"*) for multi-file or architectural tasks where the user explicitly trades interactive grilling/approval pauses for **single-pass autonomous delivery**.

## Core Contract

- **ZERO clarifying questions. ZERO plan-approval pauses.** Do not stop to ask the user to validate a plan or pick between reversible design options.
- **Never skip engineering quality.** Fast means cutting *human round-trips*, NOT cutting architecture, verification, or safety rails.

## 5-Step Single-Pass Execution Loop

### 1. Silent Context Harvest (Fill Missing Gaps From the Repo)
Before editing any file, infer implicit expectations from primary sources:
- Read `AGENTS.md`, `README.md`, `docs/GLOSSARY.md`, `docs/GOTCHAS.md`, and relevant `docs/adr/`.
- Use **CodeGraph** (`codegraph_explore` / `codegraph callers`) before `grep`/`find` to inspect neighboring implementations, existing utilities, data shapes, UI tokens, and test patterns.
- Match the codebase's existing conventions 1:1 so filled-in gaps feel native and aligned with the user's unspoken expectations.

### 2. Internal 1-Shot Blueprint + Self-Red-Team (No Pause)
Form a tight internal plan (target files, data shapes, invariants, test seams, verification commands) and immediately run a fast internal sanity check:
- Does this obey `AGENTS.md` layer boundaries, Ponytail YAGNI ladder, and `GOTCHAS.md`?
- Are illegal states prevented by types (`sealed` classes, discriminated unions, schemas)?
- What edge cases or indirect callers (`codegraph callers`) could break?
- **Only stop if hitting an irreversible one-way door** not already authorized by the prompt: destructive production data/schema drop, irreversible financial/billing side effects, paid external API spend, or adding a heavy unapproved third-party dependency when an existing/stdlib option works. Every reversible code/design decision is yours to make cleanly.

### 3. Build End-to-End (Minimal Surgical Edits)
- Implement across all required files cleanly in one unbroken pass.
- Follow `deprecated/` snapshot rules for replaced UI and keep root/docs tidy per `MARKDOWN_RULES.md`.
- Write targeted tests at public seams (and property-based invariants for math/state/parsing logic when a test harness exists).
- Strip AI boilerplate, dead guards, and narrating comments (`/unslop` mindset) before verifying.

### 4. Fresh Verification & Blast-Radius Check
- Run all allowed static & test commands (`lint`, `typecheck`, `tests`, `build`, and `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` when relevant).
- If any check fails, stop speculative edits, diagnose root cause, apply the smallest fix, and re-verify.
- Check at least one nearby caller/behavior for regressions.
- Update any affected doc (`README.md`, `docs/`) in the same pass.

### 5. Transparent Closeout Report (10-Second User Audit)
Deliver a tight, high-signal summary containing:
1. **What changed:** concise summary + exact modified/created files.
2. **Assumptions Made:** every gap you filled in on the user's behalf (one bullet per decision, noting how easy it is to flip if they prefer otherwise).
3. **Literal Verification Output:** fresh command results (or `BLOCKED`).
4. **`Could not verify`:** anything unexecuted + exact manual check steps.
5. **Suggested Commit Message:** strictly **Conventional Commits v1.0.0** (`<type>[optional scope][!]: <description>`). Still obey read-only git / NEVER RESTORE unless the user explicitly asked to commit/push.
