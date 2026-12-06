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

Project-specific rules above win on stack, architecture, UI, and domain. Nothing (defaults or skills) overrides read-only git, NEVER RESTORE, or Conventional Commits. Full detail of the long rules (Trust Pyramid, Case D steps, Case B/C contracts): `.agents/skills/skill-router/reference/workflow-rules.md`, read only the section you need.

### 1. Git, Commits, CodeGraph, and Safety (non-negotiable)

- CodeGraph (required in every racflow repo): always use `codegraph_explore` (MCP) or `codegraph explore "<symbols or question>"` / `codegraph callers <symbol>` BEFORE grep, find, or raw reads to locate or understand code. If `.codegraph/` does not exist yet, set it up first without asking: install the CLI only if `codegraph` is missing (`npm install -g @colbymchenry/codegraph`, pre-approved), then `codegraph init --yes --local-only`. After code changes, `codegraph sync`. The index self-ignores (`.codegraph/.gitignore`), so it is never committed.
- Git read-only only: `status`, `diff`, `diff --cached`, `log`, `show`, `blame`, `branch --show-current`. NEVER run `add`, `commit`, `push`, `pull`, `checkout`, `restore`, `reset`, `stash`, `clean`, `merge`, `rebase`, `cherry-pick`, `revert`, `switch`, `tag`, `init` unless the user instructs that single action. NEVER RESTORE.
- Conventional Commits v1.0.0 for every commit message or PR title: `<type>[scope][!]: <description>` with `feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert`, imperative lowercase description, optional why-body and `BREAKING CHANGE:` footer.
- Security and verification skills may run freely (`bash .agents/skills/security-sast-fix/scripts/security-scan.sh .`, CodeQL DBs only in `/tmp/`). Dynamic/DAST targets loopback only.
- Ask before `rm -rf` on user dirs or adding third-party dependencies. Never commit or print secrets; they live in gitignored `.env*` with placeholders in `.env.example`.

### 2. Pick the Case (Match Process to Real Diff Size)

- Case A `/case-a` Quick: question, probe, or small non-breaking change in 1-3 named files.
- Case B `/case-b` (`/fast-ship`, "just build it", "don't ask"): Case D scope in one autonomous pass, Requirement Ledger, zero pauses except one-way doors (section 4).
- Case C `/case-c` Propose & Fix: cause unclear or several files; investigate, one proposal, one "go", fix and verify in the same chat.
- Case D `/case-d` Architectural: new subsystem, >3 files with alignment, unnamed files, schema migration, or breaking contract. Feature folder `<docs>/features/<slug>/`, Steps 0-7, procedure in `.agents/skills/case-d/SKILL.md`. "Case C Step N" in old prompts means Case D Step N.
- Guardrail: a Case D task without `/case-d`, `/grill-with-docs`, `/poteto-mode`, `/case-b`, or an explicit speed override means do NOT edit implementation files. Name it Architectural, propose a kebab-case `<slug>`, say Step 0 (Capture) is next (or offer `/case-b` / `/case-c`), and wait.
- Case D never silently narrows, defers, or drops a requirement or existing capability; it runs the traceability gate at every handoff and ends each step with the gate result, `Progress:` line, and a filled-in `Next Step (Copy-Paste)` block (details in the case-d skill).

### 3. Multi-Feature and Subagents

- Specs, plans, and tickets live only under `features/<slug>/`, never root `docs/SPEC.md` or `docs/TASKS.md`.
- Parallel workers need disjoint Owned Files in `TASKS.md`, edit only their files, and never touch shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); the parent updates those. Check `adr/` numbers before adding an ADR.

### 4. Approval Gates (even in Case B unless the prompt authorizes)

Destructive schema/data migrations, irreversible public API breaks, heavy new dependencies when a stdlib/existing option exists, production infra or deploy changes, financial/billing/destructive actions.

### 5. Engineering Constraints

- Subtract before you add: delete/simplify -> YAGNI -> existing utilities -> stdlib -> native APIs -> installed deps -> minimal new code. Surgical edits only; fix root causes.
- On failure: stop cascading edits, build a red repro, read full errors, test falsifiable hypotheses, minimal fix, re-verify.
- Replayable state changes define retry and dedup semantics. Money and metrics are computed in code, never prose (`benchmark-checklist` for perf/ML numbers).
- Proof before claims: run fresh verification this turn and paste literal output, or write `BLOCKED` with the reason. Say `Source changed`, `Automated checks pass`, or `Runtime verified`. End audits with `Could not verify`. After compaction re-verify from the real diff.
- Recurring fixes go UP the Trust Pyramid (code/types > static analysis > tests/verification > prose > human review); keep prose lean.

### 6. Skills and Docs (Load Only What the Task Needs)

- Skills live in `.agents/skills/` (symlinked to `.claude/skills/`); never install them globally unless the user runs `scripts/install-remote.sh`. Only `skill-router`, `humanizer`, and `context7` are auto-loaded. For any non-trivial task, read `.agents/skills/skill-router/SKILL.md`, pick the one fitting skill, and read only that skill's `SKILL.md` (hidden skills cannot be loaded with the Skill tool). Users can still type `/<name>`. Skills NEVER override `AGENTS.md`.
- Library or framework API, config, setup, or migration question, or code calling a third-party API: use `context7` (current docs via `npx ctx7@latest`) before relying on memory. Never put secrets or proprietary code in its queries.
- Text a human will read outside chat (docs, README, PR and commit bodies, issues, and UI copy: labels, buttons, headings, empty states, errors, toasts, onboarding, landing pages): run `humanizer` in embedded mode on it before writing. Not for chat replies or code.
- Docs under `docs/` are not auto-loaded; read only what the task needs (`WORKFLOW.md`, `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md`, `adr/`, active `features/<slug>/`).

### 7. Working Style and Doc Sync

- Caveman voice is ON by default for every chat reply. At session start read `.agents/skills/caveman/SKILL.md` once and follow it until the user says "stop caveman" or "normal mode" (`/ultracave`, `/megacave` switch intensity). Its break rules apply: security warnings, irreversible actions, questions to the user, and anything persisted (code, comments, commits, docs, PRs) are written in normal prose.
- Lead with the answer (command, path, or finding). Concise, no fluff, no fake estimates.
- Update `README.md` and every affected `docs/` file in the same task, following `MARKDOWN_RULES.md`. A task is not done while a doc it outdated is unchanged.
<!-- END:radhofan-workflow-defaults -->
