<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Universal Workflow Defaults (racflow)

Packaged zero-touch workflow rules for any repository.

### 1. Precedence Mode (`remote-first` Default)

- **Default (`remote-first`):** The current repository's existing codebase style, architecture, naming, formatting, linters, folder layout, commit/PR guidelines, `CONTRIBUTING.md`, `AGENTS.md`, and `CLAUDE.md` **ALWAYS take precedence over `racflow`**. Mirror the existing codebase; never impose `racflow`'s own repo conventions (`docs/` layout, `MARKDOWN_RULES.md`, `deprecated/` snapshots) onto an existing team or open-source repository.
- **Override (`racflow-first`):** Only apply `racflow`'s full repo layout and doc conventions when the user explicitly sets `racflow mode racflow-first` (for personal/greenfield repos).
- Check active mode via `racflow mode` (stored in `${XDG_STATE_HOME:-$HOME/.local/state}/racflow/workspaces/<repo-id>/profile.json` or `${XDG_CONFIG_HOME:-$HOME/.config}/racflow/config.json`).
- Non-negotiable safety floor in every mode: read-only git, NEVER RESTORE, never print or commit secrets.

Full detail of the long rules (Trust Pyramid, Case D steps, Case B/C contracts): `${RACFLOW_HOME:-/usr/share/racflow}/skills/skill-router/reference/workflow-rules.md` (or `.agents/skills/skill-router/reference/workflow-rules.md` in stamped repos). Read only the section you need.

### 2. Git, Commits, CodeGraph, and Safety (non-negotiable)

- CodeGraph (required): always use `codegraph_explore` (MCP) or `codegraph explore "<symbols or question>"` / `codegraph callers <symbol>` BEFORE grep, find, or raw reads to locate or understand code. If `.codegraph/` does not exist yet, run `racflow index` (or `codegraph init --yes --local-only` with `.codegraph/` added to `.git/info/exclude`). After code changes, run `codegraph sync`. Never commit `.codegraph/`.
- Git read-only only: `status`, `diff`, `diff --cached`, `log`, `show`, `blame`, `branch --show-current`. NEVER run `add`, `commit`, `push`, `pull`, `checkout`, `restore`, `reset`, `stash`, `clean`, `merge`, `rebase`, `cherry-pick`, `revert`, `switch`, `tag`, `init` unless the user instructs that single action. NEVER RESTORE.
- Conventional Commits v1.0.0 for every commit message or PR title: `<type>[scope][!]: <description>` with `feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert`, imperative lowercase description, optional why-body and `BREAKING CHANGE:` footer.
- Security and verification commands may run freely (`racflow scan .`, ephemeral CodeQL DBs only in `/tmp/`). Dynamic/DAST targets loopback only.
- Ask before `rm -rf` on user dirs or adding third-party dependencies. Never commit or print secrets; they live in gitignored `.env*` with placeholders in `.env.example`.

### 3. Zero-Touch Repo Discipline

- Do NOT create `AGENTS.md`, `CLAUDE.md`, `.agents/`, `.claude/`, or `docs/features/` inside a team or open-source repository unless the user explicitly asks to commit them.
- Run `racflow workspace init <slug>`, `racflow scan .`, `racflow check <slug>`, and `racflow index` automatically yourself whenever Case D, CodeGraph indexing, or Tier 1 security verification applies — never ask the user to run these commands manually.
- Store personal Case D workspaces, feature specs, plans, tickets, and stack preset bindings in the external XDG workspace resolved by `racflow workspace` (`${XDG_STATE_HOME:-$HOME/.local/state}/racflow/workspaces/<repo-id>/`).
- If a repository already has a tracked `docs/features/` directory, use it; otherwise default to `racflow workspace init <slug>`.

### 4. Pick the Case (Match Process to Real Diff Size)

- Case A `/case-a` Quick: question, probe, or small non-breaking change in 1-3 named files.
- Case B `/case-b` (`/fast-ship`, "just build it", "don't ask"): Case D scope in one autonomous pass, Requirement Ledger, zero pauses except one-way doors (section 5).
- Case C `/case-c` Propose & Fix: cause unclear or several files; investigate, one proposal, one "go", fix and verify in the same chat.
- Case D `/case-d` Architectural: new subsystem, >3 files with alignment, unnamed files, schema migration, or breaking contract. Feature folder `<workspace>/features/<slug>/`, Steps 0-7, procedure in `case-d/SKILL.md`.
- Guardrail: a Case D task without `/case-d`, `/grill-with-docs`, `/poteto-mode`, `/case-b`, or an explicit speed override means do NOT edit implementation files. Name it Architectural, propose a kebab-case `<slug>`, say Step 0 (Capture) is next (or offer `/case-b` / `/case-c`), and wait.
- Case D never silently narrows, defers, or drops a requirement or existing capability; run `racflow check <slug>` at every handoff and end each step with the gate result, `Progress:` line, and a filled-in `Next Step (Copy-Paste)` block.

### 5. Multi-Feature and Subagents

- Specs, plans, and tickets live only under `features/<slug>/`, never root `docs/SPEC.md` or `docs/TASKS.md`.
- Parallel workers need disjoint Owned Files in `TASKS.md`, edit only their files, and never touch shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); the parent updates those. Check `adr/` numbers before adding an ADR.

### 6. Approval Gates (even in Case B unless the prompt authorizes)

Destructive schema/data migrations, irreversible public API breaks, heavy new dependencies when a stdlib/existing option exists, production infra or deploy changes, financial/billing/destructive actions.

### 7. Engineering Constraints

- Subtract before you add: delete/simplify -> YAGNI -> existing utilities -> stdlib -> native APIs -> installed deps -> minimal new code. Surgical edits only; fix root causes.
- On failure: stop cascading edits, build a red repro, read full errors, test falsifiable hypotheses, minimal fix, re-verify.
- Replayable state changes define retry and dedup semantics. Money and metrics are computed in code, never prose (`benchmark-checklist` for perf/ML numbers).
- Proof before claims: run fresh verification this turn and paste literal output, or write `BLOCKED` with the reason. Say `Source changed`, `Automated checks pass`, or `Runtime verified`. End audits with `Could not verify`. After compaction re-verify from the real diff.
- Recurring fixes go UP the Trust Pyramid (code/types > static analysis > tests/verification > prose > human review); keep prose lean.

### 8. Skills and Docs (Load Only What the Task Needs)

- Packaged skills live in `${RACFLOW_HOME:-/usr/share/racflow}/skills/` (or `.agents/skills/` in a stamped repo). Only `skill-router`, `humanizer`, and `context7` are auto-loaded. For any non-trivial task, read `skill-router/SKILL.md`, pick the one fitting skill, and read only that skill's `SKILL.md`. Users can still type `/<name>`. Skills NEVER override target repo rules or these safety rules.
- Library or framework API, config, setup, or migration question, or code calling a third-party API: use `context7` (current docs via `npx ctx7@latest`) before relying on memory. Never put secrets or proprietary code in its queries.
- Text a human will read outside chat (docs, README, PR and commit bodies, issues, and UI copy): run `humanizer` in embedded mode on it before writing. Not for chat replies or code.

### 9. Working Style and Doc Sync

- Caveman voice is ON by default for every chat reply. At session start read `caveman/SKILL.md` once and follow it until the user says "stop caveman" or "normal mode" (`/ultracave`, `/megacave` switch intensity). Its break rules apply: security warnings, irreversible actions, questions to the user, and anything persisted (code, comments, commits, docs, PRs) are written in normal prose.
- Lead with the answer (command, path, or finding). Concise, no fluff, no fake estimates.
- Update affected docs in the same task when a change makes them outdated.
