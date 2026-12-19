<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# AGENTS.md

Rules for any AI agent (Claude, Gemini, Codex, Cursor, Antigravity, etc.) working in this repo. Read fully before editing.

## What The Project Is

`racflow` is Radhofan's Trust-Pyramid AI coding workflow template. It combines Radhofan's repo conventions (`AGENTS.md`, Split-Mode `MARKDOWN_RULES.md`, `README.md`, repo-local skills, strict read-only git boundaries, Conventional Commits v1.0.0, deprecated UI snapshots) with Lauren Tan's (`@poteto`) inverted Trust Pyramid, `pstack`, `how`, and `brainmaxxing`; Matt Pocock's AI Hero main flow and complete skill library (`mattpocock/skills`); Vaibhav's three-stage fresh-context review workflow and Superpowers/Ponytail discipline (`vaibhav-space/my-ai-coding-workflow`, `obra/superpowers`); Chris Titus Tech's portable layout and validation scripts (`ChrisTitusTech/titstack`); Cloudflare's `security-audit`; and a 3-tier verification stack (SAST/SCA/Secrets, PBT, Dynamic/DAST, Lightweight Formal, Diff-Scoped Mutation). Read `README.md` first.

## Structure (non-negotiable)

The layout is in `README.md`. Follow it; do not invent new top-level folders.

- Root holds only `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, the thin `CLAUDE.md` pointer, and `Makefile` (plus hidden `.agents/`, `.claude/`, `.claude-plugin/`). Every other MD file belongs in `docs/` (or inside `rules/`, `template/`, `presets/`, `prompts/`, or `.agents/skills/`).
- `bin/racflow`, `rules/workflow-defaults.md`, and `packaging/` (`PKGBUILD`, `nfpm.yaml`, `build-packages.sh`) provide the zero-touch Linux package and CLI so all capabilities run externally with 0 files inside target repositories.
- `docs/assets/` holds custom light/dark SVG/PNG graphics rendered in `README.md` (no Mermaid diagrams).
- `template/` holds the clean starter files stamped into new project repositories by `scripts/init-project.sh`.
- `.agents/skills/` is the canonical repo-local skill library (84 skills; only `skill-router`, `humanizer`, and `context7` are model-invoked, the rest load on demand through the router; caveman voice is on by default via `template/AGENTS.md`). `.claude/skills` is a relative symlink to `../.agents/skills`. `.agents/plugin/` and `.claude-plugin/` expose the repo as a zero-touch plugin for Claude Code and Antigravity. Never install skills into a global agent directory unless the user explicitly runs `scripts/install-remote.sh` or asks.
- `prompts/` holds the three fresh-context review prompts (`planning.md`, `critical-plan-review.md`, `production-readiness-review.md`) and `plan-template.html`.
- `presets/` holds stack-specific `AGENTS.md` sections distilled from Radhofan's real projects.
- `enforcement/` holds optional hard guardrails (Claude Code deny rules, git-write blocker hook, Codex rules, and pre-commit hook).
- `scripts/` holds deterministic automation (`init-project.sh`, `install-remote.sh`, `sync-skills.sh`, `security-scan.sh`, `validate.sh`).
- Every MD file at root, in `docs/`, in `presets/`, and in `template/` must follow Split-Mode `MARKDOWN_RULES.md`. Third-party upstream skill files inside `.agents/skills/` keep their upstream formatting and license attribution.

## Documentation Routing

Read only the documents needed for the task. Do not assume files under `docs/` are loaded automatically.

- `docs/ROADMAP.md` for the verified ledger of implemented capabilities and upcoming milestones (`Agent Orchestration`, `Software Factory`).
- `docs/WORKFLOW.md` for the unified Trust-Pyramid engineering flow (lifecycle routing, Matt Pocock's flow, Poteto playbooks, three-stage review, and context hygiene).
- `docs/SKILLS.md` for the full 84-skill catalog, invocation rules, and skill authoring guidelines.
- `docs/SECURITY.md` for the 3-tier verification & security stack (Semgrep, CodeQL, OSV-Scanner, Gitleaks, PBT, Schemathesis/Playwright/Nuclei, Quint/CrossHair/Z3, Mutation testing).
- `docs/TUTORIAL.md` for the step-by-step global Linux install, repo usage, and `racflow mode` (`repo-first` / `racflow-first`) tutorial.
- `docs/REMOTE_USAGE.md` for zero-touch remote/plugin usage and `--stealth` (`.git/info/exclude`) coworker-safe overlays.
- `docs/README_GUIDE.md` for how to build 30k-star Landing Page `README.md` files with custom graphics.
- `docs/ENFORCEMENT.md` for optional tool deny rules, hooks, and read-only git enforcement.
- `docs/THIRD_PARTY_NOTICES.md` for upstream licenses and attributions.

## Allowed Commands for AI Agents

- CodeGraph (required): always use `codegraph_explore` (MCP) or `codegraph explore "<symbols or question>"` BEFORE grep, find, or raw reads. If `.codegraph/` is missing, run `codegraph init --yes --local-only` first (install with `npm install -g @colbymchenry/codegraph` only if the CLI is missing); `codegraph sync` after changes.
- Allowed: `./scripts/validate.sh`, `./scripts/sync-skills.sh`, `./scripts/security-scan.sh ...`, `./scripts/init-project.sh --dry-run ...`, `./scripts/install-remote.sh --dry-run ...`, `semgrep ...`, `codeql ...`, `osv-scanner ...`, `gitleaks ...`, `bash -n ...`, `shellcheck ...`, and read-only inspection commands (`ls`, `find`, `rg`, `python3`, `git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git blame`, `git branch --show-current`).
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git pull`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`, `git init`, `git switch`) on your own. The user handles git. NEVER RESTORE.
- **Conventional Commits v1.0.0 (mandatory):** Whenever explicitly instructed by the user to commit/push, or when drafting commit messages/PR titles, strictly follow Conventional Commits v1.0.0 (`https://www.conventionalcommits.org/en/v1.0.0/`): `<type>[optional scope][!]: <description>` (`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`). Never invent custom commit formats.
- NEVER modify `~/.claude`, `~/.codex`, `~/.gemini`, or `~/.agents` unless the user explicitly asks for it in the prompt.

## Skills

Skills live in `.agents/skills/` (symlinked to `.claude/skills/`). Only `skill-router`, `humanizer`, and `context7` are model-invoked; for a non-trivial task read `.agents/skills/skill-router/SKILL.md`, pick the one fitting skill, and read only its `SKILL.md` (every other skill sets `disable-model-invocation: true`, so keep it that way when adding skills). Use the matching skill when the task fits, and remember that skills NEVER override the rules in this file (especially read-only git, NEVER RESTORE, Conventional Commits v1.0.0, clean root, and `MARKDOWN_RULES.md`).

- Creating or editing any repo Markdown file: `markdown-rules`.
- Editing or authoring skills or agent docs: `writing-for-agents`.
- Auditing changes before the user commits: `production-readiness-review`, `blast-radius`, `interrogate`, or `pr-readiness`.
- Planning or shaping major changes to this template: `grill-with-docs` -> `to-spec` -> `to-tickets` or `poteto-mode`.

## Working Style

- Push recurring corrections UP the Trust Pyramid: fix architecture, scripts, validators, or tests before adding prose rules.
- Route corrections to the narrowest durable scope: universal rules belong in `template/AGENTS.md`, stack rules in `presets/`, reusable procedures in `.agents/skills/`, and repo-only rules in this file.
- Run `./scripts/validate.sh` after changing scripts, templates, skills, or layout, and paste literal output as evidence.
- Never commit or print secrets.
- Docs: update `README.md`, `docs/SKILLS.md`, `docs/WORKFLOW.md`, `docs/SECURITY.md`, `docs/REMOTE_USAGE.md`, or `docs/ENFORCEMENT.md` in the same task whenever a change makes them outdated. A task is not done while a doc it makes outdated is left as it was.
