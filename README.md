<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# radhofan-ai-coding-workflow

Radhofan's ready-to-use AI coding workflow template for any software repository. It unifies Radhofan's established repo conventions (`AGENTS.md`, `MARKDOWN_RULES.md`, `README.md`, deprecated UI snapshots, read-only git boundaries, and repo-local skills) with Matt Pocock's AI Hero main flow and complete skill library, Vaibhav's three-stage fresh-context review workflow with Superpowers and Ponytail engineering rules, and Chris Titus Tech's portable multi-agent layout, planning templates, and validation scripts.

## Project Architecture

One self-contained workflow repository that both follows its own rules and stamps a clean, repo-local AI setup into any new or existing project. Every coding agent (Claude Code, Codex, Antigravity, Gemini CLI, Cursor) reads `AGENTS.md` first, discovers skills from `.agents/skills/` (symlinked to `.claude/skills/`), and never depends on hidden global agent state.

### 1. Layout

| Folder | What goes in |
|---|---|
| `AGENTS.md`, `CLAUDE.md`, `MARKDOWN_RULES.md`, `README.md` | the root rules, thin Claude Code pointer, Markdown rules, and overview of this template repo |
| `template/` | the starter files stamped into every new project (`AGENTS.md`, `CLAUDE.md`, `MARKDOWN_RULES.md`, `README.md`, `skills-lock.json`, `.env.example`, `deprecated/`, and `docs/`) |
| `.agents/skills/` | the canonical repo-local library of 59 skills (all 39 Matt Pocock skills, 11 Superpowers skills, Cloudflare `security-audit`, `ui-ux-pro-max`, `impeccable`, `ai-project-manager`, `im-lost`, `pr-readiness`, `production-readiness-review`, `security-sast-fix`, and `markdown-rules`) |
| `.claude/skills` | relative symlink to `../.agents/skills` so Claude Code and Agent Skills harnesses share one copy |
| `prompts/` | the three fresh-context review prompts (`planning.md`, `critical-plan-review.md`, `production-readiness-review.md`) and `plan-template.html` |
| `presets/` | drop-in `AGENTS.md` stack sections (`flutter-mvvm.md`, `nextjs-shadcn.md`, `python-kedro-ml.md`, `react-vite-ts.md`) |
| `enforcement/` | optional mechanical guardrails (`claude-settings.example.json`, `block-git-writes.sh`, `codex-default.rules`, `pre-commit`) |
| `scripts/` | deterministic shell scripts (`init-project.sh`, `sync-skills.sh`, `security-scan.sh`, `validate.sh`) |
| `docs/` | every reference MD file (`WORKFLOW.md`, `SKILLS.md`, `SECURITY.md`, `README_GUIDE.md`, `ENFORCEMENT.md`, `THIRD_PARTY_NOTICES.md`) |

### 2. Tools

Each tool and layer has one job, so nothing has two sources of truth.

| Tool | What it does here<img width="330" height="0"> | Docs |
|---|---|---|
| `AGENTS.md` | single source of truth for agent rules across every harness | [docs](template/AGENTS.md) |
| `CLAUDE.md` | three-line pointer so Claude Code automatically loads `AGENTS.md` | [docs](template/CLAUDE.md) |
| `MARKDOWN_RULES.md` | strict Markdown formatting rules for every repo doc | [docs](MARKDOWN_RULES.md) |
| `.agents/skills/` | portable Agent Skills folder shared with `.claude/skills` via symlink | [docs](docs/SKILLS.md) |
| Matt Pocock main flow | `/grill-with-docs` -> `/to-spec` -> `/to-tickets` -> `/implement` -> `/code-review` -> `/retro` | [docs](docs/WORKFLOW.md) |
| Three-stage review prompts | fresh-context planning, adversarial plan critique, and diff-grounded audit | [docs](prompts/planning.md) |
| Superpowers and Ponytail | process discipline, TDD, root-cause debugging, and minimal surgical edits | [docs](docs/WORKFLOW.md) |
| Planning docs and `GOTCHAS.md` | repo-wide `GLOSSARY.md`, `GOTCHAS.md`, `ROADMAP.md`, `adr/`, plus isolated `docs/features/<slug>/{SPEC,PLAN,TASKS}.md` | [docs](docs/WORKFLOW.md) |
| `scripts/init-project.sh` | stamps the template, skills, symlink, optional stack preset, and installs/syncs CodeGraph (`.codegraph/`) | [docs](scripts/init-project.sh) |
| CodeGraph (`@colbymchenry/codegraph`) | local-only knowledge graph (`.codegraph/`) used via `codegraph_explore` or `codegraph explore` before grep/find | [docs](https://github.com/colbymchenry/codegraph) |
| Semgrep and CodeQL | local SAST security scanners runnable by agents (`scripts/security-scan.sh`) to detect and fix vulnerabilities | [docs](docs/SECURITY.md) |
| `scripts/validate.sh` | checks required files, skill frontmatter, Markdown rules, and script syntax | [docs](scripts/validate.sh) |

### 3. Decisions

| Decision | Why |
|---|---|
| `AGENTS.md` as single source of truth with thin `CLAUDE.md` pointer | every agent reads one rulebook without maintaining duplicate instruction files |
| skills live in `.agents/skills/` with `.claude/skills` symlinked | skills stay inside each repo (never in a global agent install) and work across Claude Code, Codex, Antigravity, and Gemini CLI |
| read-only git only, NEVER RESTORE, zero git writes | agents can inspect `git status` and `git diff` during audits while the user keeps total control of git history and working tree state |
| only `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and `CLAUDE.md` at root | the repository root stays clean; `GLOSSARY.md`, `GOTCHAS.md`, `SPEC.md`, `ROADMAP.md`, `TASKS.md`, and ADRs live under `docs/` |
| lifecycle routing (`Spike`, `Bounded`, `Architectural`) | small 1 to 3 file tasks stay fast while multi-file or risky work runs the full grilling, spec, review, and verification loop |
| `AGENTS.md` always overrides skills | upstream skills that suggest git commits or global installs never break Radhofan's repository boundaries |
| stack presets kept separate in `presets/` | core workflow stays language-agnostic while Flutter, Next.js, Kedro ML, and React Vite rules drop in on demand |
| hard guardrails in `enforcement/` stay opt-in | Markdown rules guide behavior everywhere, and teams can add hook or deny-rule locks where allowed |

### 4. Where to Read

| Need | What it covers<img width="430" height="0"> | Docs |
|---|---|---|
| end-to-end workflow | lifecycle routing, Matt Pocock main flow, three-stage review, and smart-zone context rules | [docs](docs/WORKFLOW.md) |
| all 59 skills | categorized inventory of Matt Pocock, Superpowers, Cloudflare, UI/UX, Titstack, and Radhofan skills | [docs](docs/SKILLS.md) |
| security scanning | installing and running Semgrep, CodeQL, and `security-audit` to find and fix vulnerabilities | [docs](docs/SECURITY.md) |
| README guideline | how to write and verify `README.md` (Alexey Grigorev framework + Radhofan template) | [docs](docs/README_GUIDE.md) |
| hard guardrails | Claude Code deny rules, `block-git-writes.sh` hook, Codex rules, and pre-commit hook | [docs](docs/ENFORCEMENT.md) |
| upstream licenses | MIT licenses and attribution for every incorporated project | [docs](docs/THIRD_PARTY_NOTICES.md) |
| starter `AGENTS.md` | the master template copied into every new project | [docs](template/AGENTS.md) |
| repo maintenance rules | rules for editing this template repo itself | [docs](AGENTS.md) |
| MD file rules | how every Markdown file must be written | [docs](MARKDOWN_RULES.md) |

## Main Workflow

Every non-trivial task follows one combined spine that blends lifecycle routing with Matt Pocock's AI Hero main flow and Vaibhav's fresh-context verification gates.

| Stage | Trigger or Skill<img width="290" height="0"> | Output |
|---|---|---|
| 0. Route | `Spike`, `Bounded` (1 to 3 named files), or `Architectural` (>3 files or breaking) | right-sized process so small tasks stay fast and big work stays safe |
| 1. Align and Shape | `/grill-with-docs` (or `/wayfinder` for multi-session fog, `/prototype` for runnable questions) | confirms `<slug>` in `ROADMAP.md`, updates `GLOSSARY.md` and cross-cutting `adr/` |
| 2. Spec and Plan | `/to-spec` + `prompts/planning.md` | writes `features/<slug>/SPEC.md` and `PLAN.md` with test seams, stops before code |
| 3. Red-Team Plan | `prompts/critical-plan-review.md` in a fresh chat or subagent | audits `features/<slug>/` against real code, logs verdict and mitigations in `PLAN.md` |
| 4. Slice | `/to-tickets` (when multi-session) | writes `features/<slug>/TASKS.md` with blocking edges and disjoint Owned Files |
| 5. Build | `/implement` or `/tdd` (with `systematic-debugging` on failures and Ponytail surgical edits) | red-green-refactor slices strictly inside ticket Owned Files |
| 6. Audit | `/code-review` + `prompts/production-readiness-review.md` in a fresh chat or subagent | read-only diff audit against `features/<slug>/SPEC.md`, literal output, `Could not verify` |
| 7. Improve | `/retro` and `docs/GOTCHAS.md` | environment and rule fixes so repeat mistakes never happen twice |

## How to Run

Preview stamping this template into a target project directory without writing files:

```bash
./scripts/init-project.sh --dry-run /path/to/your-project
```

Initialize a new or existing project with the full workflow, all 54 skills, `.claude/skills` symlink, and an optional stack preset (`flutter-mvvm`, `nextjs-shadcn`, `python-kedro-ml`, or `react-vite-ts`):

```bash
./scripts/init-project.sh --preset nextjs-shadcn /path/to/your-project
```

Upgrade an existing project's Universal Workflow Defaults block in `AGENTS.md` without touching its project-specific rules:

```bash
./scripts/init-project.sh --upgrade-defaults --with-prompts /path/to/existing-project
```

Initialize a lighter project with only the core daily skills (`core` bundle) instead of all 54 skills:

```bash
./scripts/init-project.sh --bundle core /path/to/your-project
```

Repair or recreate the `.claude/skills` symlink inside any project:

```bash
./scripts/sync-skills.sh /path/to/your-project
```

Validate this template repository (files, skill frontmatter, Markdown rules, and shell syntax):

```bash
./scripts/validate.sh
```

## Core Engineering Value

The whole template is built on these values, before any stack or library choice.

Radhofan's core engineering values:

| Value | What it means<img width="420" height="0"> | Docs |
|---|---|---|
| `AGENTS.md` | required, the rules every agent reads first | [docs](AGENTS.md) |
| `MARKDOWN_RULES.md` | required, how every MD file is written | [docs](MARKDOWN_RULES.md) |
| `README.md` | required, what the project is and where to read | this file |
| local skills | skills live in `.agents/skills/` (symlinked to `.claude/skills`), never in an installed coding agent | [docs](docs/SKILLS.md) |
| CodeGraph | every coding repo is indexed locally with `@colbymchenry/codegraph` (`.codegraph/`, gitignored) during init and upgrade | [docs](https://github.com/colbymchenry/codegraph) |
| read-only git | agents may read git status and diffs for audits, NEVER write or restore | [docs](docs/ENFORCEMENT.md) |

External core engineering values incorporated into this template:

| Source | What we take from it<img width="330" height="0"> | Docs |
|---|---|---|
| How to write a good README | the structure and clarity of every `README.md` | [docs](https://aishippingblog.com/p/how-to-write-a-good-readme) |
| Matt Pocock Skills (AI Hero) | the idea-to-ship main flow, `GLOSSARY.md` + ADRs, smart-zone context hygiene, and all 39 skills | [docs](https://github.com/mattpocock/skills) |
| ChrisTitusTech `titstack` | canonical `.agents/skills/` layout, `SPEC`/`ROADMAP`/`TASKS` templates, doc routing, and validation scripts | [docs](https://github.com/ChrisTitusTech/titstack) |
| Vaibhav `my-ai-coding-workflow` | lifecycle routing, three-stage fresh-context review prompts, `GOTCHAS.md`, and hard enforcement gates | [docs](https://github.com/vaibhav-space/my-ai-coding-workflow) |
| Obra `superpowers` | `using-superpowers`, `brainstorming`, `writing-plans`, `systematic-debugging`, `test-driven-development`, and `verification-before-completion` | [docs](https://github.com/obra/superpowers) |
| Dietrich Gebert `ponytail` | YAGNI-first ladder, minimal surgical edits, and root-cause fixes | [docs](https://github.com/DietrichGebert/ponytail) |
| ayghri `i-have-adhd` | lead with the answer, concise structure, zero conversational fluff | [docs](https://github.com/ayghri/i-have-adhd) |
| Semgrep and GitHub CodeQL | local static security analysis and dataflow taint detection with agent-driven remediation | [docs](docs/SECURITY.md) |
| Cloudflare `security-audit-skill` | trust-boundary vulnerability hunting, validation, and remediation methodology | [docs](https://github.com/cloudflare/security-audit-skill) |
| `ui-ux-pro-max-skill` and `impeccable` | UI/UX design intelligence, craft polish, accessibility, and critique skills | [docs](docs/SKILLS.md) |
