<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Project Name

One-paragraph plain-English summary of what this project is, who uses it, what problem it solves, and the main pieces that make it work.

## Project Architecture

Short summary of the architecture pattern and why the folder structure stays predictable across features.

### 1. Layout

| Folder | What goes in<img width="420" height="0"> |
|---|---|
| `src/` | main application source code |
| `tests/` | automated unit and integration tests |
| `deprecated/` | snapshots of replaced UI code and assets, never deleted |
| `.agents/skills/` | repo-local AI agent skills (symlinked to `.claude/skills`) |
| `docs/` | every MD file of the project except `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and `CLAUDE.md` |
| `.env.example` | environment variable placeholders to copy into `.env` |

### 2. Tools

Each tool has one job, so nothing has two sources of truth.

| Tool | What it does here<img width="400" height="0"> | Docs |
|---|---|---|
| Primary framework | replace with your main runtime or framework | [docs](https://example.com) |
| Linter and typechecker | replace with your static check command | [docs](https://example.com) |
| Test runner | replace with your test harness | [docs](https://example.com) |

### 3. Decisions

| Decision | Why<img width="460" height="0"> |
|---|---|
| every MD file in `docs/` | the root stays clean, only `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and `CLAUDE.md` live there |
| old UI moved to `deprecated/` | nothing is lost when a screen or widget is redesigned |
| skills kept inside `.agents/skills/` | zero hidden dependency on global coding agent installs |
| read-only git for AI agents | agents audit diffs safely while the user owns all git history and state |

### 4. Where to Read

| Need | What it covers<img width="420" height="0"> | Docs |
|---|---|---|
| daily workflow | Case A / B / C playbook, ready-to-paste prompts, and command cheat sheet | [docs](docs/WORKFLOW.md) |
| roadmap | repo-wide phases and Active Features index | [docs](docs/ROADMAP.md) |
| feature workspaces | per-feature `SPEC.md`, `PLAN.md`, and `TASKS.md` folders (`docs/features/<slug>/`) | [docs](docs/features/README.md) |
| shared language | canonical domain terminology | [docs](docs/GLOSSARY.md) |
| known gotchas | mistakes agents have repeated in this repo | [docs](docs/GOTCHAS.md) |
| decision log | architecture decision records | [docs](docs/adr/README.md) |
| old UI | what is archived in `deprecated/` | [docs](deprecated/README.md) |
| the rules | what an agent or a person must follow | [docs](AGENTS.md) |
| MD files | how to write them | [docs](MARKDOWN_RULES.md) |
| README guide | how to structure and verify `README.md` | [docs](docs/README_GUIDE.md) |

## Features

| Feature | What it does<img width="400" height="0"> | Folder |
|---|---|---|
| Core feature | replace with the main user-facing feature | `src/` |

## How to Run

Install dependencies and copy the environment placeholders:

```bash
cp .env.example .env
```

Run the local verification checks:

```bash
# replace with your lint, typecheck, and test commands
```

## Core Engineering Value

The whole project is built on these values, before any tool or library choice.

Radhofan's core engineering values:

| Value | What it means<img width="420" height="0"> | Docs |
|---|---|---|
| `AGENTS.md` | required, the rules every agent reads first | [docs](AGENTS.md) |
| `MARKDOWN_RULES.md` | required, how every MD file is written | [docs](MARKDOWN_RULES.md) |
| `README.md` | required, what the project is and where to read | this file |
| local skills | skills live in `.agents/skills/` (symlinked to `.claude/skills`), never in an installed coding agent | |
| CodeGraph | local `.codegraph/` index (`@colbymchenry/codegraph`, gitignored) used before grep/find | [docs](https://github.com/colbymchenry/codegraph) |

External core engineering values specific to this project:

| Source | What we take from it<img width="330" height="0"> | Docs |
|---|---|---|
| How to write a good README | the shape of this README | [docs](https://aishippingblog.com/p/how-to-write-a-good-readme) |
| `radhofan-ai-coding-workflow` | unified AI workflow, Matt Pocock main flow, Superpowers, Ponytail, and review gates | |
