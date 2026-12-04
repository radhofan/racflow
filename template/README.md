<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

<h1 align="center">Project Name</h1>

<p align="center">
  <strong>One-sentence value proposition describing who this project is for and what problem it solves.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Stack-Replace%20Me-0ea5e9?style=flat-square" alt="Stack">
  <img src="https://img.shields.io/badge/Commits-Conventional%20v1.0.0-f43f5e?style=flat-square" alt="Conventional Commits v1.0.0">
</p>

<p align="center">
  <a href="#quick-start">Quick Start</a> &nbsp;·&nbsp;
  <a href="#architecture">Architecture</a> &nbsp;·&nbsp;
  <a href="#features">Features</a> &nbsp;·&nbsp;
  <a href="#verification">Verification</a> &nbsp;·&nbsp;
  <a href="#documentation">Docs</a>
</p>

---

One concise plain-English paragraph explaining what this project does, who uses it, and how its main pieces fit together. *(Optional: embed a custom dark/light visual graphic from `docs/assets/` using `<picture>` right below this paragraph.)*

## Quick Start

```bash
cp .env.example .env
# install dependencies and start the app
```

## Architecture

Short 2-sentence overview of the architectural pattern and why the folder structure stays predictable across features.

| Folder | What goes in |
|---|---|
| `src/` | main application source code |
| `tests/` | automated unit, integration, and property-based tests |
| `deprecated/` | snapshots of replaced UI code and assets, never deleted |
| `.agents/skills/` | repo-local AI agent skills (symlinked to `.claude/skills`) |
| `docs/` | every MD file except `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and `CLAUDE.md` |
| `.env.example` | environment variable placeholders to copy into `.env` |

## Features

| Feature | What it does | Folder |
|---|---|---|
| Core feature | replace with the main user-facing feature | `src/` |

## Verification

```bash
# replace with your lint, typecheck, unit, and property-based test commands
bash .agents/skills/security-sast-fix/scripts/security-scan.sh .
```

## Documentation

| Need | What it covers | Docs |
|---|---|---|
| Daily workflow | Case A / B / C / D playbook (`/case-a`..`/case-d`), Poteto playbooks, and prompts | [WORKFLOW.md](docs/WORKFLOW.md) |
| Roadmap | repo-wide phases and Active Features index | [ROADMAP.md](docs/ROADMAP.md) |
| Feature workspaces | per-feature `ORIGIN.md`, `SPEC.md`, `PLAN.md`, and `TASKS.md` folders | [features](docs/features/README.md) |
| Shared language | canonical domain terminology | [GLOSSARY.md](docs/GLOSSARY.md) |
| Known gotchas | traps agents have hit in this repo (pruned via `/meditate`) | [GOTCHAS.md](docs/GOTCHAS.md) |
| Decision log | architecture decision records | [ADRs](docs/adr/README.md) |
| Agent rules | strict boundaries, Trust Pyramid, Conventional Commits v1.0.0 | [AGENTS.md](AGENTS.md) |

---

<details>
<summary><strong>Tools, Decisions & Core Engineering Values</strong></summary>

| Tool | What it does here | Docs |
|---|---|---|
| Primary framework | replace with your main runtime or framework | [docs](https://example.com) |
| Linter & typechecker | replace with your static check command | [docs](https://example.com) |
| Test & verification stack | unit, property-based, and security checks | [docs](https://example.com) |

- **Trust Pyramid:** push recurring fixes UP into architecture, types, lints, and tests before adding prose.
- **Clean Root & Deprecated Archive:** root holds only `README.md`, `AGENTS.md`, `MARKDOWN_RULES.md`, and `CLAUDE.md`; replaced UI moves to `deprecated/`.
- **CodeGraph First & Read-Only Git:** local `.codegraph/` index before grep/find; agents never mutate git history and follow Conventional Commits v1.0.0 when asked to commit.

</details>
