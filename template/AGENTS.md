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

### 1. Git and Safety Boundaries (non-negotiable)

- Read-only git commands are allowed for diff inspection and audits: `git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git branch --show-current`.
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git pull`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`, `git cherry-pick`, `git revert`, `git switch`, `git tag`, `git init`). The user handles git. NEVER RESTORE.
- NEVER run destructive shell operations (`rm -rf` on user directories) or install new third-party dependencies without asking the user first.
- Never commit or print secrets. Secrets live in gitignored `.env` / `.env.local` with safe placeholders in `.env.example`.

### 2. Lifecycle Routing and Auto-Reminder Guardrail

Match process weight to the actual diff size, not how small the task feels.

- Case A (`Spike`, feasibility or quick probe): run one cheap probe command or read target files, then report the finding and recommendation in 2 to 3 sentences.
- Case B (`Bounded`, isolated bugfix or small additive change in 1 to 3 named files, non-breaking): inspect target code and `GOTCHAS.md`, act on the best interpretation without unnecessary clarifying questions, apply the smallest surgical fix, and verify with fresh command output. Propose in chat first only if altering public API contracts, database schemas, migrations, or financial logic.
- Case C (`Architectural`, more than 3 files, any unnamed file, new subsystem, schema migration, or breaking contract change): run the 6-step Idea-to-Ship main flow below before writing implementation code.
- Auto-reminder guardrail: if the user asks for a Case C (`Architectural`) task without typing `/grill-with-docs` or a planning command, do NOT start editing implementation files. Tell the user the task is `Architectural`, state which step of the 6-step flow comes next (starting with Step 1 `/grill-with-docs` or Step 2 planning), and wait for their go-ahead. Before closing a Case C build, remind the user to open a fresh chat for Step 6 (`/code-review` + `production-readiness-review`) before committing.

### 3. Case C: Idea-to-Ship 6-Step Main Flow

1. Align (same chat): run `/grill-with-docs` (or `/wayfinder` for huge multi-session fog, `/prototype` for runnable design questions). Update `GLOSSARY.md` with shared terms and record key trade-offs in `adr/`.
2. Spec and Plan (same chat): run `/to-spec` and `prompts/planning.md` (or update `SPEC.md`, `ROADMAP.md`, and `TASKS.md` via `ai-project-manager`). Stop once the plan is published and wait for user approval before writing code.
3. Red-Team Plan (fresh chat or subagent): review the draft plan against real code and `GOTCHAS.md` using `prompts/critical-plan-review.md` with a YAGNI brake.
4. Slice (planning chat, only when multi-session): run `/to-tickets` to split the spec into vertical tracer-bullet tickets with explicit blocking edges. Keep steps 1 to 4 in one unbroken context window inside the smart zone (~150k tokens).
5. Build (fresh chat per ticket, or same chat if single-session): run `/implement` or `/tdd` (`test-driven-development`: red -> green -> refactor) at agreed test seams.
6. Audit (fresh chat or subagent): run `/code-review` and `prompts/production-readiness-review.md` (`production-readiness-review` / `pr-readiness`) before the user commits.
7. Close the loop: run `/retro` after a hard session before clearing, and add any mistake repeated twice to `GOTCHAS.md`.

### 4. Risk-Based Approval Gates

Require explicit user approval before:

- Architectural changes or new subsystems.
- Database schema or data migrations.
- Public API contract changes.
- Adding new third-party dependencies or heavy assets.
- Infrastructure, Docker, reverse proxy, or production deployment config changes.
- Financial or destructive actions.

### 5. Engineering Constraints (Ponytail and Superpowers)

- Ponytail ladder: YAGNI -> existing codebase utilities -> standard library -> native platform APIs -> installed dependencies -> minimum working code.
- Surgical edits only: touch only lines strictly needed for the request. Never reformat or refactor unrelated adjacent code.
- Root-cause focus: fix the underlying cause where callers route through instead of patching symptoms.
- Systematic failure recovery (`systematic-debugging` / `diagnosing-bugs`): when a check fails, stop speculative cascading edits, read complete error output, form one concrete hypothesis, apply the minimal fix, and re-verify.
- Safe retries and idempotency: state-changing operations that can be replayed must define explicit retry semantics and deduplication.
- Deterministic arithmetic: never compute currency, tax, or financial math in prose; delegate to deterministic code.
- Verification before completion (`verification-before-completion`): never claim tests pass or a bug is fixed without running fresh verification commands in the current turn and pasting literal output, or writing `BLOCKED` with the reason. End audits with `Could not verify`. After a context compaction, re-verify from the real diff rather than the summary.

### 6. Documentation Routing and Default Skills

Do not assume files under `docs/` are loaded automatically; load only what the task needs: `README.md`, `MARKDOWN_RULES.md`, `WORKFLOW.md` (quick Case A / B / C cheat sheet), `GLOSSARY.md`, `GOTCHAS.md`, `SPEC.md`, `ROADMAP.md`, `TASKS.md`, and `adr/`.

Skills live locally inside `.agents/skills/` (symlinked to `.claude/skills/`). Never install skills into a global agent directory. Model-invoked skills trigger automatically when relevant; user-invoked skills run when typed:

- Creating or editing any `.md` file: `markdown-rules`.
- Unsure which workflow skill fits: `/ask-matt`.
- Aligning requirements and domain language: `/grill-with-docs` (or `/grill-me` outside code) and `domain-modeling`.
- Deepening modules or auditing architecture: `codebase-design` and `/improve-codebase-architecture`.
- Test-first implementation: `tdd` / `test-driven-development`.
- Hard bugs or regressions: `diagnosing-bugs` / `systematic-debugging`.
- Pre-commit diff and readiness audit: `code-review`, `production-readiness-review`, and `pr-readiness`.
- Skills NEVER override `AGENTS.md`.

### 7. Working Style and Doc Sync

- Lead with the answer: command, file path, or direct finding first. Concise output, zero fluff, no fake time estimates, no "I haven't run the app" disclaimers.
- Docs: update `README.md` and every affected doc in `docs/` in the same task, obeying `MARKDOWN_RULES.md`. A task is not done while a doc it makes outdated is left as it was.
<!-- END:radhofan-workflow-defaults -->
