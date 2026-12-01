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
## Universal Workflow Defaults (radhofan-ai-coding-workflow)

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

- Case A (`Spike`, feasibility or quick probe): run one cheap probe command or CodeGraph/`/how`/`/why` read, then report the finding and recommendation in 2 to 3 sentences.
- Case B (`Bounded`, isolated bugfix or small additive change in 1 to 3 named files, non-breaking): inspect target code and `GOTCHAS.md`, act on the best interpretation without unnecessary clarifying questions, apply the smallest surgical fix, and verify with fresh command output. Propose in chat first only if altering public API contracts, database schemas, migrations, or financial logic.
- Case C (`Architectural`, more than 3 files, any unnamed file, new subsystem, schema migration, or breaking contract change): run the feature-scoped 7-step flow below before writing implementation code.
- Case D (`Autonomous Fast-Track`, opt-in blazing-fast Case C via `"Case D"`, `/fast-ship`, `"just build it"`, `"no back and forth"`, or `"don't ask"`): Case C scope executed in **one unbroken autonomous pass** with zero grilling or plan-approval pauses. Silently harvest repo context (`AGENTS.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`, `adr/`, CodeGraph neighbors) to fill missing gaps intelligently, self-red-team internally, implement end-to-end, run fresh verification, and list `Assumptions Made` at the end. Only pause on irreversible/destructive one-way doors (prod data drop, billing/financial side effects, unapproved heavy dependencies).
- Auto-reminder guardrail: if the user asks for a Case C (`Architectural`) task without typing `/grill-with-docs`, `/poteto-mode`, `/fast-ship` (Case D), or an explicit speed override, do NOT start editing implementation files. Tell the user the task is `Architectural`, propose a short kebab-case feature `<slug>`, state which step of Case C comes next (or offer Case D `/fast-ship` if they want blazing-fast autonomous execution), and wait for their go-ahead. Before closing a Case C build, remind the user to open a fresh chat for Step 6 (`/code-review` + `/blast-radius` + `production-readiness-review`) against `features/<slug>/` before committing.

### 4. Case C: Feature-Scoped 7-Step Flow

Every Case C feature uses its own isolated folder under `<docs>/features/<slug>/` (`docs/features/<slug>/`, or `docs/docs/features/<slug>/` in Kedro repos; or `~/.local/share/radhofan-workflow/workspaces/<repo>/features/<slug>/` in coworker-safe stealth/remote mode). Repo-wide shared docs (`WORKFLOW.md`, `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md`, `adr/`) stay at `<docs>/`.

1. Align (Chat 1): run `/grill-with-docs` + `/architect` (or `/wayfinder` into `features/<slug>/wayfinder/` for huge fog, `/arena` for contested designs, `/prototype` for runnable questions). Confirm `<slug>`, register in `ROADMAP.md`, update `GLOSSARY.md`, and put only cross-cutting decisions in `adr/`.
2. Spec and Plan (Chat 1, same chat): run `/to-spec` and `prompts/planning.md` to write `features/<slug>/SPEC.md` (what, invariants, and test seams; add a `Quint` model via `formal-spec-check` for high-stakes state machines) and `features/<slug>/PLAN.md`. Stop once published and wait for user approval before touching implementation files.
3. Red-Team Plan (Chat 2, fresh chat or subagent): review `features/<slug>/SPEC.md` and `features/<slug>/PLAN.md` against real source code and `GOTCHAS.md` using `prompts/critical-plan-review.md` with a YAGNI brake. Log accepted mitigations and verdict in `features/<slug>/PLAN.md`.
4. Slice (Chat 1, only when multi-session): run `/to-tickets` to write `features/<slug>/TASKS.md` with vertical tracer-bullet tickets (`T1`, `T2`), explicit blocking edges, and disjoint Owned Files per ticket. Keep steps 1 to 4 in one unbroken context window inside the smart zone (~150k tokens).
5. Build (Chat 3, fresh chat per ticket or same chat if single-session): run `/implement` or `/tdd` (plus `property-based-testing` for invariants and `/unslop` before closing) strictly inside the ticket's Owned Files at the agreed test seams.
6. Audit (Chat 4, fresh chat or subagent): run `/code-review`, `/blast-radius`, `/interrogate`, `security-sast-fix` (`security-scan.sh`), and `prompts/production-readiness-review.md` (`production-readiness-review` / `pr-readiness`) against `features/<slug>/SPEC.md` and `TASKS.md` before the user commits.
7. Close the loop: run `/retro` and `/meditate` after a hard session before clearing — promote repeat prose traps UP the Trust Pyramid into types, lints, or tests, append truly non-automatable traps to `GOTCHAS.md`, and mark `<slug>` as `Done` in `ROADMAP.md` when shipped.

**Mandatory Case C Step-Handoff Rule (Never Leave the User Guessing):** At the end of EVERY Case C step (Steps 1 through 6), ALWAYS finish your response with a **`Next Step (Copy-Paste)`** section stating:
- **Next step:** exact step number and name (e.g. `Step 3 of 7: Red-Team Plan`)
- **Chat to use:** `Stay in this chat` OR `Open a FRESH chat`
- **Ready-to-paste prompt:** one fenced ` ```text ` block adapted from `<docs>/WORKFLOW.md` (or `im-lost/SKILL.md`) with the real `<slug>`, real `<docs>` path (`docs` or `docs/docs`), and exact next ticket ID (`T1`, `T2`, ...) **already filled in** — zero unfilled placeholders.

### 5. Case D: Autonomous Fast-Track (`/fast-ship`, Zero Back-and-Forth)

When the user explicitly triggers Case D (`"Case D"`, `/fast-ship`, `"just build it"`, `"blazing fast"`, `"no back and forth"`):

1. **Silent context harvest:** inspect `AGENTS.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`, `adr/`, and neighboring code via CodeGraph to infer unspoken conventions, types, and UI tokens without asking questions.
2. **Internal 1-shot plan & self-red-team:** verify architecture fit, YAGNI, and caller blast radius internally without pausing for plan approval.
3. **Implement & self-audit in one pass:** apply minimal surgical edits, write behavioral/property tests, run `/unslop`, and run all allowed checks (`lint`, `typecheck`, `tests`, `security-scan.sh` as relevant) until green.
4. **Pause ONLY on irreversible one-way doors:** destructive data/schema drops, financial/billing side effects, paid API spend, or unapproved heavy new dependencies. Make every reversible design call yourself.
5. **Close with an `Assumptions Made` section:** explicitly list every gap you filled in (plus literal verification output, `Could not verify`, and a Conventional Commits v1.0.0 message) so the user can review or adjust in seconds.

### 6. Multi-Feature and Multi-Subagent Ownership

- Never write feature specs, plans, or tickets into singleton root `docs/SPEC.md` or `docs/TASKS.md`; always scope them under `features/<slug>/`.
- Before dispatching parallel worker subagents on the same feature, verify their tickets in `features/<slug>/TASKS.md` declare completely disjoint Owned Files.
- Parallel worker subagents edit ONLY their assigned source and test files and report findings back. Worker subagents NEVER concurrently edit shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); only the parent session updates shared docs after workers finish.
- Check existing numbers in `adr/` before creating a new repo-wide ADR file so parallel chats never collide on ADR IDs.

### 7. Risk-Based Approval Gates

Require explicit user approval before (even in Case D, unless explicitly authorized in the prompt):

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

Do not assume files under `docs/` are loaded automatically; load only what the task needs: `README.md`, `MARKDOWN_RULES.md`, `README_GUIDE.md`, `WORKFLOW.md`, `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md`, `adr/`, and the active feature folder `features/<slug>/{SPEC.md, PLAN.md, TASKS.md}`.

Skills live locally inside `.agents/skills/` (symlinked to `.claude/skills/`). Never install skills into a global agent directory unless the user explicitly runs `scripts/install-remote.sh`. Model-invoked skills trigger automatically when relevant; user-invoked skills run when typed:

- Lost or unsure what to do: `/im-lost` (universal router), `/poteto-mode` (goal-driven playbooks), `/fast-ship` (Case D blazing-fast autonomous delivery), or `/ask-matt`.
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
