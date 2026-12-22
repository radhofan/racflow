<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/racrail-banner-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/assets/racrail-banner-light.svg">
    <img src="docs/assets/racrail-banner-light.svg" alt="Racrail engineering workflow and Trust Pyramid" width="100%">
  </picture>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-10b981?style=flat-square" alt="MIT license"></a>
  <a href="docs/SKILLS.md"><img src="https://img.shields.io/badge/Skills-84%20Portable-0ea5e9?style=flat-square" alt="84 Portable Skills"></a>
  <a href="docs/SECURITY.md"><img src="https://img.shields.io/badge/Verify-SAST%20%C2%B7%20SCA%20%C2%B7%20PBT%20%C2%B7%20Formal-f59e0b?style=flat-square" alt="3-Tier Verification"></a>
  <a href="docs/REMOTE_USAGE.md"><img src="https://img.shields.io/badge/Harnesses-Claude%20%C2%B7%20Codex%20%C2%B7%20Antigravity%20%C2%B7%20Cursor-8b5cf6?style=flat-square" alt="Supported Harnesses"></a>
  <a href="https://www.conventionalcommits.org/en/v1.0.0/"><img src="https://img.shields.io/badge/Commits-Conventional%20v1.0.0-f43f5e?style=flat-square" alt="Conventional Commits v1.0.0"></a>
</p>

<p align="center">
  <a href="#quick-start">Quick Start</a> &nbsp;·&nbsp;
  <a href="docs/CONTRIBUTING.md">Contributing</a> &nbsp;·&nbsp;
  <a href="#the-trust-pyramid">Trust Pyramid</a> &nbsp;·&nbsp;
  <a href="#idea-to-ship-workflow">Workflow</a> &nbsp;·&nbsp;
  <a href="#whats-inside-the-box">What's Inside</a> &nbsp;·&nbsp;
  <a href="#3-tier-verification-stack">Verification</a> &nbsp;·&nbsp;
  <a href="#global-install--attach">Install &amp; Attach</a> &nbsp;·&nbsp;
  <a href="#roadmap">Roadmap</a>
</p>

---

**AI coding agents make generating code almost free — the real bottleneck is trusting, navigating, and verifying it.**

`racrail` is a complete, battle-tested AI engineering system that installs once globally on Linux and attaches **zero-touch** to any repository without leaving a single tracked file behind. It unifies **Lauren Tan's (`@poteto`) Trust Pyramid, `pstack`, `how`, and `brainmaxxing`**, **Matt Pocock's AI Hero Idea-to-Ship flow (39 skills)**, **Obra Superpowers (11 skills)**, **Vaibhav's 3-stage fresh-context review prompts**, **Cloudflare's `security-audit`**, **CodeGraph-first navigation**, **Conventional Commits v1.0.0**, and a **3-tier verification stack** tailored for **Dart/Flutter, Python, and TypeScript**.

## Quick Start

Install `racrail` once as a Linux package and use every capability across any repository (your own, a team repo, or an OSS fork) with **0 files** inside the target repo:

```bash
# 1. Install once on Linux (inert by default — zero bleed into unattached repos)
sudo make install PREFIX=/usr
# Rootless: make install PREFIX="$HOME/.local"
# Arch Linux: (cd packaging && makepkg -si)
# Tarball / .deb / .rpm: make dist

# 2. Attach to any repo where you want racrail (hidden in .git/info/exclude, 0 git status noise)
cd /path/to/any-repo
racrail attach                      # Default: remote-first (current codebase style always wins)
racrail status                      # Check attached/detached state, mode, workspace

# 3. Detach cleanly anytime (0 leftover files)
racrail detach

# See all commands and explanations
racrail --help
```

Once attached, AI agents handle workspaces (`racrail workspace`), CodeGraph indexing (`racrail index`), Tier 1 security scans (`racrail scan`), and Case D traceability gates (`racrail check`) automatically.

> [!TIP]
> Inside any repo, pick your flow with **`/case-a`** (Quick), **`/case-b`** (Fast Ship, alias `/fast-ship`), **`/case-c`** (Propose & Fix), or **`/case-d`** (Architectural, Step 0–7) — or type **`/im-lost`** anytime to auto-detect your exact next step and get a copy-paste prompt.

## The Trust Pyramid

Adapted from Lauren Tan's (*"All Code Is Slop (Except Mine)"*) inverted **Poteto Pyramid**. Leverage is widest and cheapest at the top (`codebase` and `static analysis`), while `prose` and `human review` are the most fragile and expensive layers. Every time an agent repeats a mistake, this workflow pushes the fix **UP** into architecture, types, linters, or automated tests — and prunes stale prose with `/meditate`.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/racrail-trust-pyramid-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/assets/racrail-trust-pyramid-light.svg">
    <img src="docs/assets/racrail-trust-pyramid-light.svg" alt="Racrail Trust Pyramid from codebase and static analysis through verification, prose, and human review" width="100%">
  </picture>
</p>

## Idea-to-Ship Workflow

Every task starts by sizing the real diff and speed preference: **`Quick` (Case A / `/case-a`)** for probes or 1–3 file surgical fixes, **`Fast Ship` (Case B / `/case-b`, alias `/fast-ship`)** for single-pass autonomous delivery with a Requirement Ledger and `Assumptions Made`, **`Propose & Fix` (Case C / `/case-c`)** for read-only investigation -> one in-chat proposal -> same-chat fix and verify, or **`Architectural` (Case D / `/case-d`)** for multi-file interactive alignment inside isolated `docs/features/<slug>/` workspaces with an immutable `ORIGIN.md` requirement ledger and `check-traceability.sh` gate so scope is never silently dropped.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/racrail-workflow-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/assets/racrail-workflow-light.svg">
    <img src="docs/assets/racrail-workflow-light.svg" alt="Racrail workflow from cases A–D to the eight steps of Case D" width="100%">
  </picture>
</p>

## What's Inside the Box

This isn't a bare `AGENTS.md` prompt file — it is a full local engineering toolkit built from real Flutter, Python ML/FastAPI, and TypeScript/Next.js codebases:

### 1. Lauren Tan (`@poteto`) Workflows & Self-Pruning Memory (10 Skills)
- **`/poteto-mode`:** matches a high-level goal + proof condition to concrete execution playbooks (`feature`, `bug-fix`, `perf-issue`, `investigation`, `eval`), honoring read-only git and Case D gates.
- **`/how` & `/why`:** CodeGraph-first senior-engineer subsystem walkthroughs (with parallel `--critique` mode) and read-only git/ADR archaeology (`git log`/`show`/`blame`).
- **`/architect`, `/arena`, & `/unslop`:** shape deep modules & illegal-state-preventing types upfront, run blind cross-judged 2–3 subagent bakeoffs on contested designs, and strip AI-generated boilerplate before review.
- **`/blast-radius`, `/interrogate`, & `benchmark-checklist`:** trace indirect callers outside the diff via `codegraph callers`, hunt concrete boundary/concurrency/auth break scenarios, and vet performance/ML numbers (*explain the number*).
- **`/meditate` (`brainmaxxing`):** audits `AGENTS.md` and `GOTCHAS.md` in Step 7, promoting repeated prose traps UP the Trust Pyramid into types/lints/tests and deleting bloat.

### 2. Multi-Feature Isolation, Subagent Safety & Fresh-Context Review
- **Zero-collision feature folders:** every Case D build gets its own `docs/features/<slug>/{ORIGIN.md, SPEC.md, PLAN.md, TASKS.md, wayfinder/}` gated by `check-traceability.sh`, while repo-wide `ROADMAP.md`, `GLOSSARY.md`, `GOTCHAS.md`, and `adr/` stay clean at `docs/`.
- **Parallel worker ownership:** `TASKS.md` enforces disjoint Owned Files per ticket and forbids worker subagents from concurrently editing shared docs.
- **3 fresh-context review prompts:** [`prompts/planning.md`](prompts/planning.md), [`prompts/critical-plan-review.md`](prompts/critical-plan-review.md) (adversarial YAGNI brake), and [`prompts/production-readiness-review.md`](prompts/production-readiness-review.md) (diff + untracked-file audit, literal output or `BLOCKED`, `Could not verify`), plus visual [`prompts/plan-template.html`](prompts/plan-template.html).
- **Smart-zone context hygiene (~150k tokens):** explicit phase-boundary decision order (`Continue -> /clear -> /handoff -> Subagent -> /compact`) so reasoning never decays mid-build.

### 3. CodeGraph Navigation, Guardrails, Stack Presets & Standards
- **CodeGraph first:** `racrail attach` auto-installs and syncs `@colbymchenry/codegraph` into local-only `.codegraph/` (hidden in `.git/info/exclude`) so agents reach for `codegraph_explore` / `codegraph callers` before `grep`/`find`.
- **Hard mechanical guardrails (`enforcement/`):** Claude Code deny rules, [`block-git-writes.sh`](enforcement/block-git-writes.sh) PreToolUse hook (blocks all git writes & `git restore`), Codex rules, and an optional git [`pre-commit`](enforcement/pre-commit) check hook.
- **Conventional Commits v1.0.0 (mandatory):** whenever you explicitly instruct an agent to commit/push (or ask for a commit/PR title), it strictly obeys [Conventional Commits v1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) (`feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`) — never sloppy ad-hoc messages.
- **4 real-world stack presets (`presets/`):** drop-in architecture & verification rules for [`flutter-mvvm`](presets/flutter-mvvm.md), [`nextjs-shadcn`](presets/nextjs-shadcn.md), [`python-kedro-ml`](presets/python-kedro-ml.md), and [`react-vite-ts`](presets/react-vite-ts.md), plus frontend craft via `ui-ux-pro-max` and `impeccable` and safe `deprecated/` UI snapshots.

## 3-Tier Verification Stack

When the same AI writes both code and example-based unit tests, the tests mirror the agent's own blind spots. This workflow breaks that echo chamber with **3 progressive verification tiers** across Dart/Flutter, Python, and TypeScript:

| Tier | Layer | Dart / Flutter | Python (Kedro / FastAPI) | TypeScript (Next.js / Vite) |
|---|---|---|---|---|
| **Tier 1** *(Always-On)* | **SAST · SCA · Secrets · Types** | `flutter analyze`, `Semgrep`, `OSV-Scanner`, `Gitleaks` | `ruff`, `basedpyright`, `Semgrep`, `CodeQL`, `OSV-Scanner`, `Gitleaks` | `tsc --noEmit`, `eslint`, `dependency-cruiser`, `Semgrep`, `CodeQL`, `OSV-Scanner`, `Gitleaks` |
| **Tier 2** *(Logic & API)* | **PBT · API Fuzz · E2E · DAST** | `glados` / `property_testing`, `flutter test`, API-first backend DAST | `Hypothesis` + `Pandera.strategy()`, `Schemathesis` (`/openapi.json`), loopback `Nuclei` | `fast-check` (Vitest), `Schemathesis`, `Playwright`, loopback `Nuclei` / `OWASP ZAP` |
| **Tier 3** *(High-Stakes)* | **Formal Specs · Diff Mutation** | `sealed` exhaustive types, `Quint` specs, `mutation_test` | `Quint`, `CrossHair` (Z3 symbolic), `z3-solver`, diff-scoped `mutmut` | `Quint` (TLA+/Apalache), `z3-solver`, diff-scoped `StrykerJS` |

Run all four Tier 1 security scanners in one command with zero repo pollution (ephemeral CodeQL DBs build in `/tmp/`), paired with Cloudflare's 6-phase [`security-audit`](docs/SECURITY.md) skill:

```bash
bash .agents/skills/security-sast-fix/scripts/security-scan.sh .
# Or target one category: --tool sast | sca | secrets | semgrep | codeql | osv | gitleaks
```

## Global Install & Attach

Install `racrail` once as a Linux package (`/usr/bin/racrail` + `/usr/share/racrail/` or `~/.local/`), then attach or detach it per repository without adding tracked files or `git status` noise:

| Step | Command | Effect |
|---|---|---|
| **1. Install** | `sudo make install PREFIX=/usr` *(or `make install PREFIX="$HOME/.local"`)* | Installs `racrail` globally; stays inactive in unattached repos |
| **2. Attach** | `racrail attach [--mode remote-first\|racrail-first] [--preset <p>]` | Links skills, `CLAUDE.local.md`, and `.codegraph/` hidden in `.git/info/exclude` |
| **3. Detach** | `racrail detach` | Removes injected links and `.git/info/exclude` entries |
| **Help** | `racrail --help` | Lists and explains every CLI command |

Case D specs, plans, tickets, and stack preset bindings live outside target repositories at `~/.local/state/racrail/workspaces/<repo-id>/`. See [docs/TUTORIAL.md](docs/TUTORIAL.md) and [docs/REMOTE_USAGE.md](docs/REMOTE_USAGE.md).

## Roadmap

Verified against repository history and active implementation — full ledger in [docs/ROADMAP.md](docs/ROADMAP.md):

- [x] **Portable Multi-Harness Core:** single-source `AGENTS.md`, thin `CLAUDE.md`, 84 repo-local skills (router-loaded: only `skill-router`, `humanizer`, and `context7` are always in context; caveman voice on by default) (`.agents/skills/` <-> `.claude/skills`), Split-Mode `MARKDOWN_RULES.md`, and deterministic `scripts/validate.sh`.
- [x] **Idea-to-Ship Flow & Multi-Feature Isolation:** `Quick` (`/case-a`), `Fast Ship` (`/case-b` / `/fast-ship`), `Propose & Fix` (`/case-c`), and `Architectural` (`/case-d`) routing, isolated `docs/features/<slug>/` workspaces with immutable `ORIGIN.md` + `check-traceability.sh` gate, disjoint subagent Owned Files + Shared Touchpoints, `/im-lost`, and 3 fresh-context review prompts.
- [x] **Lauren Tan (`@poteto`) Integration:** inverted Trust Pyramid, `/poteto-mode`, `/how`, `/why`, `/architect`, `/arena`, `/unslop`, `/blast-radius`, `/interrogate`, `benchmark-checklist`, and `/meditate`.
- [x] **3-Tier Verification & Security Stack:** `Semgrep`, `CodeQL`, `OSV-Scanner`, `Gitleaks`, Cloudflare `security-audit`, PBT (`fast-check`/`Hypothesis`/`glados`), Dynamic/API fuzzing (`Schemathesis`/`Playwright`/`Nuclei`), Lightweight Formal (`Quint`/`CrossHair`/Z3), and diff-scoped Mutation Testing.
- [x] **Navigation, Presets, Guardrails & Standards:** auto-synced CodeGraph (`.codegraph/`), 4 stack presets (`flutter-mvvm`, `nextjs-shadcn`, `python-kedro-ml`, `react-vite-ts`), `ui-ux-pro-max` + `impeccable`, read-only git enforcement hooks, and mandatory **Conventional Commits v1.0.0**.
- [x] **Global Linux Install & Attach/Detach:** Linux package (`/usr/bin/racrail` + `/usr/share/racrail/`), inert-by-default global install, `racrail attach` / `racrail detach` via `.git/info/exclude`, `remote-first` / `racrail-first` precedence modes, and external XDG workspaces.
- [ ] **Agent Orchestration:** autonomous multi-agent task scheduling, model-to-role routing, isolated parallel execution lanes, live event queues, and a supervision UI (e.g. `poteto/noodle` / Paperclip-style orchestrator respecting Radhofan safety gates).
- [ ] **Software Factory:** end-to-end automated ticket-to-PR pipelines connecting issue trackers, unattended build + Tier 1–3 verification runners, continuous code-gardening loops, and factory observability/cost telemetry.

## Documentation

| Guide | What it covers |
|---|---|
| [docs/ROADMAP.md](docs/ROADMAP.md) | Complete implemented capability ledger and upcoming milestones |
| [docs/WORKFLOW.md](docs/WORKFLOW.md) | Trust Pyramid, Case A/B/C/D routing, revamped Case D flow, Poteto playbooks, and context hygiene |
| [docs/SKILLS.md](docs/SKILLS.md) | Full catalog of all **84 portable skills** by category and invocation mode |
| [docs/SECURITY.md](docs/SECURITY.md) | Tier 1–3 verification & security install, scan commands, and remediation rules |
| [docs/TUTORIAL.md](docs/TUTORIAL.md) | Step-by-step global Linux install, repo usage, and `racrail mode` precedence tutorial |
| [docs/REMOTE_USAGE.md](docs/REMOTE_USAGE.md) | Global Linux package layout, attach/detach CLI reference, and harness behavior |
| [docs/README_GUIDE.md](docs/README_GUIDE.md) | How to craft 30k-star Landing Page `README.md` files with custom Excalidraw SVGs |
| [docs/ENFORCEMENT.md](docs/ENFORCEMENT.md) | Optional mechanical guardrails (Claude Code hooks, Codex rules, pre-commit hook) |
| [docs/THIRD_PARTY_NOTICES.md](docs/THIRD_PARTY_NOTICES.md) | Upstream MIT / Apache-2.0 licenses and attributions |

- [GitHub Issues](https://github.com/radhofan/racrail/issues) for bugs, usage questions, and feature requests.

---

<details>
<summary><strong>Repository Layout & Validation Command</strong></summary>

| Path | What goes in |
|---|---|
| `AGENTS.md`, `CLAUDE.md`, `MARKDOWN_RULES.md`, `README.md`, `Makefile` | root rulebook, thin Claude Code pointer, Split-Mode Markdown rules, landing page, and Linux package build |
| `bin/racrail`, `rules/`, `packaging/` | zero-touch Linux CLI, standalone universal workflow rules, Arch `PKGBUILD`, `nfpm.yaml`, and package builder |
| `docs/` & `docs/assets/` | all reference guides (`ROADMAP.md`, `WORKFLOW.md`, `SKILLS.md`, `SECURITY.md`, `REMOTE_USAGE.md`, etc.) and Excalidraw-style light/dark SVGs |
| `.agents/skills/` & `.claude/skills` | canonical library of **84 skills** (relative symlink `.claude/skills -> ../.agents/skills`) |
| `.agents/plugin/` & `.claude-plugin/` | zero-touch native plugin manifests for Antigravity and Claude Code |
| `template/` | starter files stamped into new repositories by `scripts/init-project.sh` |
| `prompts/` | fresh-context planning, adversarial plan critique, and production-readiness prompts + `plan-template.html` |
| `presets/` | drop-in stack rules (`flutter-mvvm`, `nextjs-shadcn`, `python-kedro-ml`, `react-vite-ts`) |
| `enforcement/` | optional hard guardrails (`block-git-writes.sh`, `claude-settings.example.json`, `codex-default.rules`, `pre-commit`) |
| `scripts/` | deterministic automation (`init-project.sh`, `install-remote.sh`, `sync-skills.sh`, `security-scan.sh`, `validate.sh`) |

Validate repository integrity, skill frontmatter, SVG XML, plugin JSON, Split-Mode Markdown rules, and shell syntax:

```bash
./scripts/validate.sh
```

</details>

<details>
<summary><strong>Skill Ecosystem Breakdown (84 Portable Skills)</strong></summary>

- **Lauren Tan (`@poteto`) — 10 skills:** `poteto-mode`, `how`, `why`, `architect`, `arena`, `unslop`, `blast-radius`, `interrogate`, `benchmark-checklist`, `meditate`
- **Multi-Layer Verification & Security — 6 skills:** `security-audit`, `security-sast-fix`, `property-based-testing`, `dynamic-verify`, `formal-spec-check`, `mutation-testing`
- **Matt Pocock AI Hero — 39 skills:** `ask-matt`, `grill-with-docs`, `to-spec`, `to-tickets`, `implement`, `implement-spec`, `wayfinder`, `improve-codebase-architecture`, `triage`, `retro`, `setup-matt-pocock-skills`, `tdd`, `diagnosing-bugs`, `code-review`, `codebase-design`, `domain-modeling`, `prototype`, `research`, `pr`, `wizard`, plus 19 productivity/in-progress/misc skills (`grill-me`, `grilling`, `handoff`, `teach`, `to-questionnaire`, `wait-what`, `writing-for-agents`, `setup-ts-deep-modules`, `software-factory`, `setup-pre-commit`, `git-guardrails-claude-code`, etc.)
- **Obra Superpowers — 11 skills:** `using-superpowers`, `brainstorming`, `writing-plans`, `executing-plans`, `systematic-debugging`, `test-driven-development`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, `dispatching-parallel-agents`, `subagent-driven-development`
- **Default-On Helpers — 5 skills:** `caveman` (default chat voice), `ultracave`, `megacave` (JuliusBrussee/caveman), `humanizer` (blader/humanizer), `context7` (upstash/context7)
- **UI Craft, Titstack & Radhofan Core — 13 skills:** `skill-router` (the only always-loaded skill), `case-a`, `case-b`, `case-c`, `case-d`, `im-lost`, `fast-ship`, `ui-ux-pro-max`, `impeccable`, `ai-project-manager`, `pr-readiness`, `production-readiness-review`, `markdown-rules`

</details>

<details>
<summary><strong>Core Engineering Values & Upstream Attributions</strong></summary>

| Source | What we take from it |
|---|---|
| **Lauren Tan (`@poteto`)** (`pstack`, `how`, `brainmaxxing`) | inverted Trust Pyramid, goal-driven playbooks, `/how`, `/why`, `/unslop`, `/blast-radius`, `/interrogate`, `/arena`, `/meditate` |
| **Matt Pocock (`mattpocock/skills`)** | Idea-to-Ship main flow, `GLOSSARY.md` + ADRs, smart-zone context hygiene, and 39 skills |
| **Obra (`superpowers`) & Vaibhav (`my-ai-coding-workflow`)** | lifecycle routing, 3-stage fresh-context review, TDD/debugging/verification discipline, `GOTCHAS.md` |
| **ChrisTitusTech (`titstack`) & Ponytail** | portable `.agents/skills/` layout, YAGNI-first ladder, minimal surgical edits, deterministic validation |
| **Cloudflare (`security-audit-skill`) & Local Scanners** | 6-phase trust-boundary auditing paired with `Semgrep`, `CodeQL`, `OSV-Scanner`, and `Gitleaks` |
| **CodeGraph (`@colbymchenry/codegraph`)** | local-only `.codegraph/` symbol & call-path exploration before grep/find |
| **Conventional Commits v1.0.0** | mandatory commit message and PR title specification |
| **Alexey Grigorev (`How to Write a Good README`)** | four-question clarity foundation upgraded to Landing Page Mode |

</details>

## Contributing

Read the [contributing guide](docs/CONTRIBUTING.md) to claim an issue, verify your changes, and open a pull request.
