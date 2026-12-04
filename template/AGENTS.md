<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# AGENTS.md

Rules for any AI agent (Claude, Gemini, Codex, Cursor, Antigravity, etc.) working in this repo. Read fully before editing.

<!-- BEGIN:project-specific-rules -->
## What The Project Is

Replace this paragraph with a short summary of the project, its stack, key dependencies, and target runtime. Read `README.md` first.

## Architecture and Structure (non-negotiable)

The layout is in `README.md`. Follow it; do not invent new top-level folders.

- Replace these bullets with your project's layer boundaries, folder rules, and single sources of truth.
- Every MD file goes in `docs/`, except `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and the thin `CLAUDE.md` pointer at the root (plus `deprecated/README.md` when snapshots exist). Follow `MARKDOWN_RULES.md`.

## Allowed Commands for AI Agents

- Allowed: replace with this repo's exact lint, typecheck, test, and build verification commands. Never run repeated tests unnecessarily; run only for real verification, error info, or debugging.
- Read-only git commands are allowed for inspection and audits (`git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git branch --show-current`).
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git pull`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`, `git cherry-pick`, `git revert`, `git switch`, `git tag`, `git init`) unless explicitly instructed by the user for that single action. The user handles git. NEVER RESTORE.

## UI Rules

- Follow this project's design system and tokens strictly. Replace this line with your design system reference.
- Do exactly the visual change requested. No unrequested design choices, no extras, no unsolicited improvements.

## Deprecated Snapshots

`deprecated/` (or `src/_unused/`) is the snapshot archive for replaced UI. Never delete old UI code or assets when replacing them.

- On any major UI rewrite or replaced screen, widget, flow, or asset, move the old files to `deprecated/` mirroring their original path before writing the new version.
- If the new file keeps the same filename, suffix the snapshot with `_legacy_<short_label>`.
- Clean up leftover imports and exports so lint and typecheck stay clean.
- Add a one-line entry to `deprecated/README.md`.
- Small tweaks (padding, colors, copy, bug fixes) do not need a snapshot.

## Project-Specific Skills

Add any stack-specific or repo-only skill triggers here (tracked in `skills-lock.json` inside `.agents/skills/`).
<!-- END:project-specific-rules -->

<!-- BEGIN:radhofan-workflow-defaults -->
## Universal Workflow Defaults (racflow)

These baseline workflow rules apply across every Radhofan repository. Project-specific rules above always take precedence on stack, architecture, UI, and domain boundaries; neither defaults nor skills ever override the read-only git, NEVER RESTORE, or Conventional Commits boundaries.

### 1. Git, Conventional Commits, CodeGraph, and Safety Boundaries (non-negotiable)

- CodeGraph (required): every repo initialized or upgraded with this workflow keeps a local `.codegraph/` index (`@colbymchenry/codegraph`, initialized with `codegraph init --yes --local-only` and refreshed with `codegraph sync`). Whenever `.codegraph/` exists, reach for CodeGraph BEFORE `grep`, `find`, or reading raw files to locate or understand code:
  - MCP tool (when available): `codegraph_explore` returns relevant symbols' verbatim source plus call paths in one call.
  - Shell (always works): `codegraph explore "<symbol names or question>"`, `codegraph node <symbol>`, `codegraph callers <symbol>`, `codegraph sync`.
- Read-only git commands are allowed for diff inspection, archaeology, and audits: `git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git blame`, `git branch --show-current`.
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git pull`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`, `git cherry-pick`, `git revert`, `git switch`, `git tag`, `git init`) on your own. The user owns git. NEVER RESTORE.
- **Conventional Commits v1.0.0 (mandatory):** Whenever the user explicitly instructs you to commit or push — or whenever you suggest a commit message or PR title — strictly follow Conventional Commits v1.0.0 (`https://www.conventionalcommits.org/en/v1.0.0/`). NEVER invent custom or casual commit formats:
  - Format: `<type>[optional scope][!]: <description>` (imperative, concise, lowercase description; optional blank-line body explaining *why*; optional `BREAKING CHANGE: <description>` footer when breaking).
  - Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
  - Examples: `feat(auth): enforce jwt issuer verification`, `fix(ledger): prevent double debit on webhook retry`, `feat(api)!: drop legacy v1 search endpoint`.
- Local security & multi-layer verification (`security-sast-fix`, `security-audit`, `property-based-testing`, `dynamic-verify`, `formal-spec-check`, `mutation-testing`) are allowed and encouraged: agents may run `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep` + `codeql` + `osv-scanner` + `gitleaks`, writing ephemeral CodeQL DBs only in `/tmp/`), triage findings with `security-audit`, apply minimal surgical fixes, and re-scan for literal clean proof. Dynamic/DAST checks MUST target `localhost` / `127.0.0.1` loopback only — never deployed endpoints.
- NEVER run destructive shell operations (`rm -rf` on user directories) or install new third-party dependencies without asking the user first.
- Never commit or print secrets. Secrets live in gitignored `.env` / `.env.local` with safe placeholders in `.env.example`.

### 2. The Trust Pyramid (Push Fixes UP, Never Bloat Prose)

Adapted from Lauren Tan's (`@poteto`) inverted Trust Pyramid (*All Code Is Slop (Except Mine)*). Leverage is highest and cost is lowest at Level 1; always push recurring fixes as high up the pyramid as possible:

1. **Codebase (Highest Leverage):** clean APIs, deep modules, illegal-state-preventing types (`sealed` classes, discriminated unions), `/architect`, `/unslop`.
2. **Static Analysis:** strict types (`tsc`, `basedpyright`, `flutter analyze`), linters, `dependency-cruiser`, SAST (`semgrep`, `codeql`), SCA (`osv-scanner`), secrets (`gitleaks`), unit tests.
3. **Verification:** property-based testing (`fast-check`, `Hypothesis` + `Pandera`, `glados`), dynamic API/UI checks (`Schemathesis`, `Playwright`), opt-in lightweight formal checks (`Quint`, `CrossHair`/Z3), diff-scoped mutation testing (`StrykerJS`, `mutmut`, `mutation_test`).
4. **Prose:** `AGENTS.md`, skills, `GOTCHAS.md` — keep lean and periodically prune/promote with `/meditate`.
5. **Human Review (Most Expensive):** `/code-review`, `/blast-radius`, `/interrogate`, `production-readiness-review`, final human sign-off.

### 3. Lifecycle Routing and Auto-Reminder Guardrail

Match process weight to the actual diff size and speed preference, not how small the task feels.

- Case A (`Quick`, `/case-a`): a question or feasibility probe (CodeGraph/`/how`/`/why` or one cheap probe, answer in 2 to 3 sentences), or an isolated non-breaking fix or small additive change in 1 to 3 named files (read target code and `GOTCHAS.md`, smallest surgical edit, fresh verification). Propose first only when altering public API contracts, schemas, migrations, or financial logic.
- Case B (`Fast Ship`, `/case-b`, alias `/fast-ship`, or `"just build it"`, `"no back and forth"`, `"don't ask"`): Case D scope executed in **one unbroken autonomous pass** with zero grilling or plan-approval pauses. Build a Requirement Ledger of every ask first, silently harvest repo context to fill gaps, self-red-team, implement end-to-end, verify, and close with every requirement marked `Done (proof level)` or `Not done (reason)` plus `Assumptions Made`. Pause only at one-way doors (section 7).
- Case C (`Propose & Fix`, `/case-c`): root cause or blast radius is not obvious yet, or the change spans several files but fits one session. Investigate read-only on the real surface, post **one** proposal (root cause with evidence, files, fix, verification and proof level, scope delta), wait for one "go", then implement and verify in the same chat. No feature folder.
- Case D (`Architectural`, `/case-d`, formerly "Case C"): new subsystem, more than 3 files with interactive alignment, any unnamed file, schema migration, or breaking contract change. Run the feature-scoped flow in section 4 before writing implementation code. Prompts that say "Case C Step N" were written before the rename and mean Case D Step N.
- Auto-reminder guardrail: if the user asks for a Case D task without typing `/case-d`, `/grill-with-docs`, `/poteto-mode`, `/case-b`, or an explicit speed override, do NOT start editing implementation files. Tell the user the task is `Architectural`, propose a short kebab-case feature `<slug>`, state that Step 0 (Capture) comes next (or offer `/case-b` for autonomous delivery, or `/case-c` if one proposal is enough), and wait. Before closing a Case D build, remind the user to open a fresh chat for Step 6.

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

### 6. Multi-Feature and Multi-Subagent Ownership

- Never write feature specs, plans, or tickets into singleton root `docs/SPEC.md` or `docs/TASKS.md`; always scope them under `features/<slug>/`.
- Before dispatching parallel worker subagents on the same feature, verify their tickets in `features/<slug>/TASKS.md` declare completely disjoint Owned Files.
- Parallel worker subagents edit ONLY their assigned source and test files and report findings back. Worker subagents NEVER concurrently edit shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); only the parent session updates shared docs after workers finish.
- Check existing numbers in `adr/` before creating a new repo-wide ADR file so parallel chats never collide on ADR IDs.

### 7. Risk-Based Approval Gates

Require explicit user approval before (even in Case B, unless explicitly authorized in the prompt):

- Destructive database schema or data migrations.
- Irreversible public API contract breaks.
- Adding heavy new third-party dependencies or assets when an existing/stdlib alternative exists.
- Production infrastructure, reverse proxy, or live deployment mutations.
- Financial, billing, or destructive actions.

### 8. Engineering Constraints (Ponytail, Poteto, and Superpowers)

- Ponytail ladder + Subtract Before You Add: delete/simplify before adding -> YAGNI -> existing codebase utilities -> standard library -> native platform APIs -> installed dependencies -> minimum surgical code.
- Surgical edits only: touch only lines strictly needed for the request. Never reformat or refactor unrelated adjacent code.
- Root-cause focus: fix the underlying cause where callers route through instead of patching symptoms.
- Systematic failure recovery (`systematic-debugging` / `diagnosing-bugs`): when a check fails, stop speculative cascading edits, build a tight red-capable repro first, read complete error output, form falsifiable hypotheses, apply the minimal fix, and re-verify.
- Safe retries and idempotency: state-changing operations that can be replayed must define explicit retry semantics and deduplication.
- Deterministic arithmetic & Explain the Number: never compute currency, tax, or financial math in prose; delegate to deterministic code, and vet any performance/ML metric with `benchmark-checklist`.
- Prove it works on the real surface (`verification-before-completion`): never claim tests pass or a bug is fixed without running fresh verification commands in the current turn and pasting literal output, or writing `BLOCKED` with the reason. End audits with `Could not verify`. After a context compaction, re-verify from the real diff rather than the summary.

### 9. Documentation Routing and Default Skills

Do not assume files under `docs/` are loaded automatically; load only what the task needs: `README.md`, `MARKDOWN_RULES.md`, `README_GUIDE.md`, `WORKFLOW.md`, `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md`, `adr/`, and the active feature folder `features/<slug>/{ORIGIN.md, SPEC.md, PLAN.md, TASKS.md}`.

Skills live locally inside `.agents/skills/` (symlinked to `.claude/skills/`). Never install skills into a global agent directory unless the user explicitly runs `scripts/install-remote.sh`. Model-invoked skills trigger automatically when relevant; user-invoked skills run when typed:

- Pick a case: `/case-a` (Quick), `/case-b` (Fast Ship, alias `/fast-ship`), `/case-c` (Propose & Fix), `/case-d` (Architectural).
- Lost or unsure what to do: `/im-lost` (universal router), `/poteto-mode` (goal-driven playbooks), or `/ask-matt`.
- Understanding & archaeology: `/how` (subsystem explainer + `--critique`) and `/why` (read-only git/ADR history).
- Architecture & competing designs: `/architect`, `/arena`, `codebase-design`, `/improve-codebase-architecture`, `/grill-with-docs`, `domain-modeling`.
- Implementation & cleanup: `tdd` / `test-driven-development`, `/unslop`, `diagnosing-bugs` / `systematic-debugging`.
- Multi-layer verification: `property-based-testing` (`fast-check`, `Hypothesis`+`Pandera`, `glados`), `dynamic-verify` (`Schemathesis`, `Playwright`, loopback `Nuclei`), `formal-spec-check` (`Quint`, `CrossHair`/Z3), `mutation-testing` (`StrykerJS`, `mutmut`, `mutation_test`), `benchmark-checklist`.
- Security scanning & audits: `security-sast-fix` (`semgrep` + `codeql` + `osv-scanner` + `gitleaks`) and `security-audit`.
- Pre-commit review & blast radius: `code-review`, `/blast-radius`, `/interrogate`, `production-readiness-review`, `pr-readiness`.
- Memory hygiene & docs: `/retro`, `/meditate`, `markdown-rules` (Split Mode).
- Frontend UI & craft: `ui-ux-pro-max` and `impeccable` (always subordinate to this repo's UI rules).
- Skills NEVER override `AGENTS.md`.

### 10. Working Style and Doc Sync

- Lead with the answer: command, file path, or direct finding first. Concise output, zero fluff, no fake time estimates, no "I haven't run the app" disclaimers.
- Docs: update `README.md` and every affected doc in `docs/` in the same task, obeying `MARKDOWN_RULES.md`. A task is not done while a doc it makes outdated is left as it was.
<!-- END:radhofan-workflow-defaults -->
