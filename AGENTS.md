<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# AGENTS.md

Rules for any AI agent (Claude, Gemini, Codex, Cursor, Antigravity, etc.) working in this repo. Read fully before editing.

## What The Project Is

`radhofan-ai-coding-workflow` is Radhofan's reusable AI coding workflow template. It combines Radhofan's repo conventions (`AGENTS.md`, `MARKDOWN_RULES.md`, `README.md`, repo-local skills, strict read-only git boundaries, deprecated UI snapshots) with Matt Pocock's AI Hero main flow and complete skill library (`mattpocock/skills`), Vaibhav's three-stage fresh-context review workflow and Superpowers/Ponytail discipline (`vaibhav-space/my-ai-coding-workflow`, `obra/superpowers`), and Chris Titus Tech's portable layout, planning documents, and validation scripts (`ChrisTitusTech/titstack`). Read `README.md` first.

## Structure (non-negotiable)

The layout is in `README.md`. Follow it; do not invent new top-level folders.

- Root holds only `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and the thin `CLAUDE.md` pointer. Every other MD file belongs in `docs/` (or inside `template/`, `presets/`, `prompts/`, or `.agents/skills/`).
- `template/` holds the clean starter files stamped into new project repositories by `scripts/init-project.sh`.
- `.agents/skills/` is the canonical repo-local skill library. `.claude/skills` is a relative symlink to `../.agents/skills`. Never install skills into a global agent directory unless the user asks explicitly.
- `prompts/` holds the three fresh-context review prompts (`planning.md`, `critical-plan-review.md`, `production-readiness-review.md`) and `plan-template.html`.
- `presets/` holds stack-specific `AGENTS.md` sections distilled from Radhofan's real projects.
- `enforcement/` holds optional hard guardrails (Claude Code deny rules, git-write blocker hook, Codex rules, and pre-commit hook).
- `scripts/` holds deterministic automation (`init-project.sh`, `sync-skills.sh`, `validate.sh`).
- Every MD file at root, in `docs/`, in `presets/`, and in `template/` must follow `MARKDOWN_RULES.md`. Third-party upstream skill files inside `.agents/skills/` keep their upstream formatting and MIT attribution.

## Documentation Routing

Read only the documents needed for the task. Do not assume files under `docs/` are loaded automatically.

- `docs/WORKFLOW.md` for the unified engineering flow (lifecycle routing, Matt Pocock's main flow, three-stage review, and context hygiene).
- `docs/SKILLS.md` for the full skill catalog, invocation rules, and skill authoring guidelines.
- `docs/SECURITY.md` for Semgrep, CodeQL, and Cloudflare `security-audit` installation and remediation rules.
- `docs/README_GUIDE.md` for how to write and review `README.md` files across Radhofan repos.
- `docs/ENFORCEMENT.md` for optional tool deny rules, hooks, and read-only git enforcement.
- `docs/THIRD_PARTY_NOTICES.md` for upstream licenses and attributions.

## Allowed Commands for AI Agents

- Allowed: `./scripts/validate.sh`, `./scripts/sync-skills.sh`, `./scripts/security-scan.sh ...`, `./scripts/init-project.sh --dry-run ...`, `semgrep ...`, `codeql ...`, `bash -n ...`, `shellcheck ...`, and read-only inspection commands (`ls`, `find`, `rg`, `python3`, `git status`, `git diff`, `git diff --cached`, `git log`, `git branch --show-current`).
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git pull`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`, `git init`, `git switch`). The user handles git. NEVER RESTORE.
- NEVER modify `~/.claude`, `~/.codex`, `~/.gemini`, or `~/.agents` unless the user explicitly asks for it in the prompt.

## Skills

Skills live in `.agents/skills/` (symlinked to `.claude/skills/`). Invoke the matching skill when the task fits, and remember that skills NEVER override the rules in this file (especially read-only git, NEVER RESTORE, clean root, and `MARKDOWN_RULES.md`).

- Creating or editing any repo Markdown file: `markdown-rules`.
- Editing or authoring skills or agent docs: `writing-for-agents`.
- Auditing changes before the user commits: `production-readiness-review` or `pr-readiness`.
- Planning or shaping major changes to this template: `grill-with-docs` -> `to-spec` -> `to-tickets` or `ai-project-manager`.

## Working Style

- Route corrections to the narrowest durable scope: universal rules belong in `template/AGENTS.md`, stack rules in `presets/`, reusable procedures in `.agents/skills/`, and repo-only rules in this file.
- Run `./scripts/validate.sh` after changing scripts, templates, skills, or layout, and paste literal output as evidence.
- Never commit or print secrets.
- Docs: update `README.md`, `docs/SKILLS.md`, `docs/WORKFLOW.md`, or `docs/ENFORCEMENT.md` in the same task whenever a change makes them outdated. A task is not done while a doc it makes outdated is left as it was.
