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
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git pull`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`, `git cherry-pick`, `git revert`, `git switch`, `git tag`, `git init`). The user handles all git writes. NEVER RESTORE.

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

These baseline workflow rules apply across every Radhofan repository. Project-specific rules above always take precedence on stack, architecture, UI, and domain boundaries; neither defaults nor skills ever override the read-only git and NEVER RESTORE boundary.

### 1. Git, CodeGraph, and Safety Boundaries (non-negotiable)

- CodeGraph (required): every repo initialized or upgraded with this workflow keeps a local `.codegraph/` index (`@colbymchenry/codegraph`, initialized with `codegraph init --yes --local-only` and refreshed with `codegraph sync`). Whenever `.codegraph/` exists, reach for CodeGraph BEFORE `grep`, `find`, or reading raw files to locate or understand code:
  - MCP tool (when available): `codegraph_explore` returns relevant symbols' verbatim source plus call paths in one call.
  - Shell (always works): `codegraph explore "<symbol names or question>"`, `codegraph node <symbol>`, `codegraph callers <symbol>`, `codegraph sync`.
- Read-only git commands are allowed for diff inspection and audits: `git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git branch --show-current`.
- Security SAST scanning and vulnerability remediation (`semgrep` and `codeql`) are allowed and encouraged: agents may run `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .`, `semgrep scan ...`, and `codeql database create/analyze ...` (writing temporary CodeQL DBs only in `/tmp/`, never in the repo), triage findings with `security-audit`, fix confirmed vulnerabilities with smallest surgical edits, and re-scan for literal clean proof. Never silence a real vulnerability with `# nosemgrep` or inline suppression comments without concrete proof of a false positive.
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git pull`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`, `git cherry-pick`, `git revert`, `git switch`, `git tag`, `git init`). The user handles git. NEVER RESTORE.
- NEVER run destructive shell operations (`rm -rf` on user directories) or install new third-party dependencies without asking the user first.
- Never commit or print secrets. Secrets live in gitignored `.env` / `.env.local` with safe placeholders in `.env.example`.

### 2. Lifecycle Routing and Auto-Reminder Guardrail

Match process weight to the actual diff size, not how small the task feels.

- Case A (`Spike`, feasibility or quick probe): run one cheap probe command or read target files, then report the finding and recommendation in 2 to 3 sentences.
- Case B (`Bounded`, isolated bugfix or small additive change in 1 to 3 named files, non-breaking): inspect target code and `GOTCHAS.md`, act on the best interpretation without unnecessary clarifying questions, apply the smallest surgical fix, and verify with fresh command output. Propose in chat first only if altering public API contracts, database schemas, migrations, or financial logic.
- Case C (`Architectural`, more than 3 files, any unnamed file, new subsystem, schema migration, or breaking contract change): run the feature-scoped 7-step flow below before writing implementation code.
- Auto-reminder guardrail: if the user asks for a Case C (`Architectural`) task without typing `/grill-with-docs` or a planning command, do NOT start editing implementation files. Tell the user the task is `Architectural`, propose a short kebab-case feature `<slug>`, state which step of the flow comes next (starting with Step 1 `/grill-with-docs` or Step 2 planning), and wait for their go-ahead. Before closing a Case C build, remind the user to open a fresh chat for Step 6 (`/code-review` + `production-readiness-review`) against `features/<slug>/` before committing.

### 3. Case C: Feature-Scoped 7-Step Flow

Every Case C feature uses its own isolated folder under `<docs>/features/<slug>/` (`docs/features/<slug>/`, or `docs/docs/features/<slug>/` in Kedro repos) so multiple features and subagents never collide. Repo-wide shared docs (`WORKFLOW.md`, `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md`, `adr/`) stay at `<docs>/`.

1. Align (Chat 1): run `/grill-with-docs` (or `/wayfinder` into `features/<slug>/wayfinder/` for huge multi-session fog, `/prototype` for runnable questions). Confirm a kebab-case `<slug>`, register it in `ROADMAP.md`, update `GLOSSARY.md`, and put only cross-cutting decisions in `adr/` (feature-local decisions belong in `features/<slug>/SPEC.md`).
2. Spec and Plan (Chat 1, same chat): run `/to-spec` and `prompts/planning.md` to write `features/<slug>/SPEC.md` (what and test seams) and `features/<slug>/PLAN.md` (how, target files, risks, and verification). Stop once published and wait for user approval before touching implementation files.
3. Red-Team Plan (Chat 2, fresh chat or subagent): review `features/<slug>/SPEC.md` and `features/<slug>/PLAN.md` against real source code and `GOTCHAS.md` using `prompts/critical-plan-review.md` with a YAGNI brake. Log accepted mitigations and verdict in `features/<slug>/PLAN.md`.
4. Slice (Chat 1, only when multi-session): run `/to-tickets` to write `features/<slug>/TASKS.md` with vertical tracer-bullet tickets (`T1`, `T2`), explicit blocking edges, and disjoint Owned Files per ticket. Keep steps 1 to 4 in one unbroken context window inside the smart zone (~150k tokens).
5. Build (Chat 3, fresh chat per ticket or same chat if single-session): run `/implement` or `/tdd` (`test-driven-development`: red -> green -> refactor) strictly inside the ticket's Owned Files at the agreed test seams.
6. Audit (Chat 4, fresh chat or subagent): run `/code-review` and `prompts/production-readiness-review.md` (`production-readiness-review` / `pr-readiness`) against `features/<slug>/SPEC.md` and `TASKS.md` before the user commits.
7. Close the loop: run `/retro` after a hard session before clearing, append any mistake repeated twice to `GOTCHAS.md`, and mark `<slug>` as `Done` in `ROADMAP.md` when shipped.

### 4. Multi-Feature and Multi-Subagent Ownership

- Never write feature specs, plans, or tickets into singleton root `docs/SPEC.md` or `docs/TASKS.md`; always scope them under `features/<slug>/`.
- Before dispatching parallel worker subagents on the same feature, verify their tickets in `features/<slug>/TASKS.md` declare completely disjoint Owned Files.
- Parallel worker subagents edit ONLY their assigned source and test files and report findings back. Worker subagents NEVER concurrently edit shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); only the parent session updates shared docs after workers finish.
- Check existing numbers in `adr/` before creating a new repo-wide ADR file so parallel chats never collide on ADR IDs.

### 5. Risk-Based Approval Gates

Require explicit user approval before:

- Architectural changes or new subsystems.
- Database schema or data migrations.
- Public API contract changes.
- Adding new third-party dependencies or heavy assets.
- Infrastructure, Docker, reverse proxy, or production deployment config changes.
- Financial or destructive actions.

### 6. Engineering Constraints (Ponytail and Superpowers)

- Ponytail ladder: YAGNI -> existing codebase utilities -> standard library -> native platform APIs -> installed dependencies -> minimum working code.
- Surgical edits only: touch only lines strictly needed for the request. Never reformat or refactor unrelated adjacent code.
- Root-cause focus: fix the underlying cause where callers route through instead of patching symptoms.
- Systematic failure recovery (`systematic-debugging` / `diagnosing-bugs`): when a check fails, stop speculative cascading edits, read complete error output, form one concrete hypothesis, apply the minimal fix, and re-verify.
- Safe retries and idempotency: state-changing operations that can be replayed must define explicit retry semantics and deduplication.
- Deterministic arithmetic: never compute currency, tax, or financial math in prose; delegate to deterministic code.
- Verification before completion (`verification-before-completion`): never claim tests pass or a bug is fixed without running fresh verification commands in the current turn and pasting literal output, or writing `BLOCKED` with the reason. End audits with `Could not verify`. After a context compaction, re-verify from the real diff rather than the summary.

### 7. Documentation Routing and Default Skills

Do not assume files under `docs/` are loaded automatically; load only what the task needs: `README.md`, `MARKDOWN_RULES.md`, `README_GUIDE.md` (how to write or review `README.md`), `WORKFLOW.md` (quick Case A / B / C playbook and ready-to-paste prompts), `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md` (Active Features index), `adr/`, and the active feature folder `features/<slug>/{SPEC.md, PLAN.md, TASKS.md}`.

Skills live locally inside `.agents/skills/` (symlinked to `.claude/skills/`). Never install skills into a global agent directory. Model-invoked skills trigger automatically when relevant; user-invoked skills run when typed:

- Lost or unsure what to do or which skill fits: `/im-lost` (scans this repo's skills and active features, or `/ask-matt` for Matt Pocock's flow).
- Creating or editing any `.md` file: `markdown-rules` (and `README_GUIDE.md` when authoring or updating `README.md`).
- Aligning requirements and domain language: `/grill-with-docs` (or `/grill-me` outside code) and `domain-modeling`.
- Deepening modules or auditing architecture: `codebase-design` and `/improve-codebase-architecture`.
- Frontend UI, design systems, visual polish, or UX critique: `ui-ux-pro-max` and `impeccable` (always subordinate to this repo's UI rules, design tokens, and "no unrequested extras" constraint).
- Test-first implementation: `tdd` / `test-driven-development`.
- Hard bugs or regressions: `diagnosing-bugs` / `systematic-debugging`.
- Security scanning, SAST remediation (`semgrep` + `codeql`), and trust-boundary audits: `security-sast-fix` and `security-audit`.
- Pre-commit diff and readiness audit: `code-review`, `production-readiness-review`, and `pr-readiness`.
- Skills NEVER override `AGENTS.md`.

### 8. Working Style and Doc Sync

- Lead with the answer: command, file path, or direct finding first. Concise output, zero fluff, no fake time estimates, no "I haven't run the app" disclaimers.
- Docs: update `README.md` and every affected doc in `docs/` in the same task, obeying `MARKDOWN_RULES.md`. A task is not done while a doc it makes outdated is left as it was.
<!-- END:radhofan-workflow-defaults -->
