# racflow Workflow Rules (Full Reference)

Full text of the long AGENTS.md sections, moved here so they load only when needed. `AGENTS.md` keeps the binding summary; this file is the detail. Read the section you need, not the whole file.

### 2. The Trust Pyramid (Push Fixes UP, Never Bloat Prose)

Adapted from Lauren Tan's (`@poteto`) inverted Trust Pyramid (*All Code Is Slop (Except Mine)*). Leverage is highest and cost is lowest at Level 1; always push recurring fixes as high up the pyramid as possible:

1. **Codebase (Highest Leverage):** clean APIs, deep modules, illegal-state-preventing types (`sealed` classes, discriminated unions), `/architect`, `/unslop`.
2. **Static Analysis:** strict types (`tsc`, `basedpyright`, `flutter analyze`), linters, `dependency-cruiser`, SAST (`semgrep`, `codeql`), SCA (`osv-scanner`), secrets (`gitleaks`), unit tests.
3. **Verification:** property-based testing (`fast-check`, `Hypothesis` + `Pandera`, `glados`), dynamic API/UI checks (`Schemathesis`, `Playwright`), opt-in lightweight formal checks (`Quint`, `CrossHair`/Z3), diff-scoped mutation testing (`StrykerJS`, `mutmut`, `mutation_test`).
4. **Prose:** `AGENTS.md`, skills, `GOTCHAS.md` — keep lean and periodically prune/promote with `/meditate`.
5. **Human Review (Most Expensive):** `/code-review`, `/blast-radius`, `/interrogate`, `production-readiness-review`, final human sign-off.

### 4. Case D: Feature-Scoped Flow (Never Drop Scope, Always Move Forward)

Every Case D feature uses its own folder under `<docs>/features/<slug>/` (`docs/features/<slug>/`, or `docs/docs/features/<slug>/` in Kedro repos; or `~/.local/share/radhofan-workflow/workspaces/<repo>/features/<slug>/` in coworker-safe stealth/remote mode), copied from `<docs>/features/_template/`. Repo-wide shared docs (`WORKFLOW.md`, `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md`, `adr/`) stay at `<docs>/`. Full procedure: `.agents/skills/case-d/SKILL.md`.

0. Capture (Chat 1): write `features/<slug>/ORIGIN.md` with the user's request and every proposal it references **verbatim**, and extract every promised item as ledger rows `R1..Rn`. `ORIGIN.md` is append-only. Register `<slug>` in `ROADMAP.md`.
1. Align (Chat 1): run `/grill-with-docs` + `/architect` (or `/wayfinder`, `/arena`, `/prototype`). Update `GLOSSARY.md`, put only cross-cutting decisions in `adr/`. End with a **Scope Delta** of every `R` or existing capability proposed for narrowing, deferral, or removal, and get explicit approval per item.
2. Spec and Plan (Chat 1): run `/to-spec` and `prompts/planning.md`. `SPEC.md` must fill `Requirement Coverage` (every `R`: `In Scope`, or `Deferred`/`Dropped` with `Approved: <date> "<quote>"`), `Existing Capability Inventory`, and `Verification Surface` (command or harness per acceptance criterion; missing harness -> `No (T0)`). Stop for approval.
3. Red-Team Plan (fresh chat or subagent): `prompts/critical-plan-review.md` reads `ORIGIN.md` first and reports ORIGIN -> SPEC drift, then plan risks against real code. Merge accepted findings back in Chat 1 and log verdict plus drift result in `PLAN.md`.
4. Slice (Chat 1, multi-session): `/to-tickets` writes `TASKS.md` from the template: `T0` harness first when needed, every `In Scope` `R` in a ticket's `Covers`, disjoint Owned Files, declared Shared Touchpoints, and a `Required Proof` level per ticket.
5. Build (fresh chat per ticket): `/implement` or `/tdd` (+ `property-based-testing`, `/unslop`) inside the ticket's Owned Files and Shared Touchpoints. Status moves `Todo` -> `Built` (automated checks green) -> `Verified` (literal proof at the required level under `- Proof:`), or `Blocked (unblock: Tn)` with a real unblock ticket. Then move to the next frontier ticket.
6. Audit (fresh chat or subagent): `/code-review` (Spec axis reads `ORIGIN.md` and `SPEC.md`), `/blast-radius`, `/interrogate`, `security-sast-fix`, and `prompts/production-readiness-review.md`, plus the gate at `--stage audit`.
7. Close the loop: `/retro` and `/meditate`; promote repeat traps UP the Trust Pyramid, append non-automatable traps to `GOTCHAS.md`, open follow-up slugs for approved `Deferred` requirements, and mark `<slug>` `Done` in `ROADMAP.md`.

**Case D hard rules:**

- **No silent scope cuts.** Never narrow, defer, or drop a requirement or an existing capability without the user's explicit, recorded approval. The original request (`ORIGIN.md`) is the target; `SPEC.md` is only a faithful projection of it.
- **Traceability gate:** run `bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug>` at the end of Steps 2, 3b, 4, every Step 5 ticket, and Step 6 (`--stage audit`), and paste its output. A step NEVER hands off while the gate fails.
- **Proof-level vocabulary:** report `Source changed`, `Automated checks pass`, or `Runtime verified`. Say "fixed" or "done" only at the ticket's `Required Proof` level; an unrebuilt or unexercised running app is not fixed.
- **Two-strike blocker rule:** report a verification blocker once. On the second encounter, open or build the unblock ticket (or give the single exact command that removes it) instead of restating it.
- **Always move forward:** handoffs name the next frontier ticket and print `Progress: <V> verified / <B> built / <T> todo / <K> blocked`. Never route the user back to re-verify a previous ticket in a fresh chat while a frontier ticket exists.

**Mandatory Case D Step-Handoff Rule (Never Leave the User Guessing):** At the end of EVERY Case D step (Steps 0 through 6), ALWAYS finish with the gate result, the Progress line, and a **`Next Step (Copy-Paste)`** section stating:
- **Next step:** exact step number and name (e.g. `Step 3 of 7: Red-Team Plan`)
- **Chat to use:** `Stay in this chat` OR `Open a FRESH chat`
- **Ready-to-paste prompt:** one fenced ` ```text ` block adapted from `<docs>/WORKFLOW.md` (or `im-lost/SKILL.md`) with the real `<slug>`, real `<docs>` path (`docs` or `docs/docs`), and exact next ticket ID **already filled in** — zero unfilled placeholders.

### 5. Case B and Case C Contracts

- **Case B (`/case-b`):** zero clarifying questions and zero plan-approval pauses; never skips architecture, verification, or safety rails; never drops part of the ask silently. Close with what changed, the Requirement Ledger (`Done (proof level)` / `Not done (reason)`), `Assumptions Made`, literal verification output, `Could not verify`, and a Conventional Commits v1.0.0 message. Full procedure: `.agents/skills/case-b/SKILL.md`.
- **Case C (`/case-c`):** one investigation, one proposal, one approval, then fix and verify in the same chat. If the real surface cannot be exercised from the session, say so in the proposal together with how to reach it, not after the fix. Proof-level vocabulary and the two-strike blocker rule apply. Full procedure: `.agents/skills/case-c/SKILL.md`.
