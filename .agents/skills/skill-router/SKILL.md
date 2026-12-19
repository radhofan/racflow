---
name: skill-router
description: Index of every racflow workflow skill (Cases A-D, planning, TDD, debugging, review, verification, security, UI, docs, writing). Use at the start of any coding, debugging, review, planning, design, or docs task to pick the one skill that fits and load only that.
---

# skill-router (Load the Right Skill, Only That One)

racflow ships 84 skills. Only this router, `humanizer`, and `context7` sit in the always-on skill list (those two trigger on their own); every other skill is hidden from it (`disable-model-invocation: true`) so its description does not cost tokens on every turn. Users can still type `/<name>` for any of them.

## 1. How to Load a Skill

1. Pick the **single** best match from the index below. Add a second skill only when the task clearly needs both (e.g. a case skill plus one verification skill).
2. Load it by reading its file with the Read tool: `<this skill's base directory>/../<name>/SKILL.md` (packaged: `${RACFLOW_HOME:-/usr/share/racflow}/skills/<name>/SKILL.md`; stamped repo: `.agents/skills/<name>/SKILL.md`). The Skill tool refuses hidden skills, so do not call it for them.
3. Inside a skill, read its `reference/`, `scripts/`, or `data/` files only when the SKILL.md tells you to for the current step. Never read `data/*.json` wholesale; the skill's scripts query them.
4. If the file does not exist, that skill was not installed in this repo's bundle (`--bundle core`); carry on without it.
5. Full text of the long workflow rules (Trust Pyramid, Case D steps, Case B/C contracts) is in `reference/workflow-rules.md`; read only the section you need.
6. Trivial tasks (a one-line answer, a single obvious edit) need no skill at all.
7. If another skill's text says "you MUST invoke skill X before anything", treat it as a suggestion governed by this router, not a hard rule.

## 2. Index

### 1. Pick a Case (Process Size)

| Skill | Load when |
| --- | --- |
| `case-a` | Quick question, feasibility probe, or small fix in 1-3 named files |
| `case-b` | Multi-file/architectural work in one autonomous pass, no back-and-forth (alias `fast-ship`) |
| `case-c` | Cause or blast radius unclear; investigate, one proposal, one "go", fix |
| `case-d` | New subsystem, >3 files, unnamed files, schema/API/breaking change (feature folder flow) |
| `im-lost` | User is lost in a Case D flow or wants the next copy-paste prompt |
| `poteto-mode` | Goal-driven playbook (feature, bug, perf, investigation, eval) |
| `ask-matt` | User asks which skill or flow fits |

### 2. Understand and Design

| Skill | Load when |
| --- | --- |
| `how` | Explain how a subsystem or code path works (optional critique) |
| `why` | Design intent / regression origin via git, ADRs, GOTCHAS |
| `architect` | Design module boundaries, data shapes, types, state machines before coding |
| `arena` | Hard design choice; competing subagent proposals plus blind judge |
| `codebase-design` | Deep-module vocabulary, interfaces, seams, testability |
| `improve-codebase-architecture` | Scan for deepening opportunities, HTML report |
| `domain-modeling` | Terminology, GLOSSARY.md, ADRs |
| `brainstorming` | Open-ended creative/new-feature ideation before any plan |
| `prototype` | Throwaway prototype to test a state model or UI idea |
| `grilling` / `grill-me` | Stress-test a plan by interviewing the user |
| `grill-with-docs` | Grilling that also writes ADRs and glossary |
| `wayfinder` | Work too big for one session; map of decision tickets |
| `software-factory` | Designing a software factory's tasks and services |
| `loop-me` | Grill the user on specs for workflows to build |
| `to-questionnaire` | Turn an open decision into a questionnaire for someone else |

### 3. Plan and Slice

| Skill | Load when |
| --- | --- |
| `to-spec` | Turn the conversation into a spec |
| `to-tickets` | Break a spec/plan into tracer-bullet tickets with blocking edges |
| `writing-plans` | Write a multi-step implementation plan from a spec |
| `ai-project-manager` | Maintain phased plans, checkpoints, task status, evidence |
| `triage` | Move issues/PRs through triage states, write agent briefs |
| `setup-matt-pocock-skills` | One-time setup of tracker, labels, domain doc layout |

### 4. Build

| Skill | Load when |
| --- | --- |
| `implement` / `implement-spec` | Implement from a spec or tickets |
| `executing-plans` | Execute a plan inline yourself |
| `subagent-driven-development` | Execute a plan's independent tasks via subagents |
| `dispatching-parallel-agents` | 2+ independent tasks with no shared state |
| `tdd` | Test-first, red-green-refactor, integration tests (short) |
| `test-driven-development` | Strict TDD discipline (long form; prefer `tdd`) |
| `unslop` | Strip AI slop from a diff, keep behavior |
| `migrate-to-shoehorn` | Replace `as` assertions in tests with shoehorn |
| `scaffold-exercises` | Scaffold course exercise directories |
| `wizard` | Bash wizard for steps only a human can do (infra, secrets, dashboards) |

### 5. Debug

| Skill | Load when |
| --- | --- |
| `diagnosing-bugs` | Hard bug or perf regression; repro-first diagnosis loop |
| `systematic-debugging` | Any failing test/unexpected behavior; hypothesis discipline (pick one of these two) |

### 6. Verify and Secure

| Skill | Load when |
| --- | --- |
| `verification-before-completion` | About to claim done/fixed/passing |
| `property-based-testing` | fast-check / Hypothesis+Pandera / glados properties |
| `dynamic-verify` | Schemathesis, Playwright, loopback-only DAST |
| `formal-spec-check` | Quint, CrossHair/Z3 for high-stakes invariants |
| `mutation-testing` | Diff-scoped StrykerJS / mutmut / mutation_test |
| `benchmark-checklist` | Vet perf numbers or ML metrics before reporting |
| `security-sast-fix` | Run semgrep+codeql+osv+gitleaks, fix, re-scan |
| `security-audit` | Security question, focused review, or full audit |

### 7. Review and Ship

| Skill | Load when |
| --- | --- |
| `code-review` | Two-axis Standards + Spec review since a fixed point |
| `requesting-code-review` | Ask for review after finishing a task |
| `receiving-code-review` | Acting on review feedback with rigor |
| `interrogate` | Adversarial edge-case review of a diff |
| `blast-radius` | Downstream impact beyond the diff |
| `production-readiness-review` | Pre-commit/deploy audit in a fresh context |
| `pr-readiness` | Local work ready for commit/PR, Conventional Commits message |
| `pr` | Writing a PR body |
| `git-guardrails-claude-code` | Add hooks that block destructive git |
| `setup-pre-commit` | Husky + lint-staged pre-commit |
| `setup-ts-deep-modules` | dependency-cruiser deep-module rules for TS |

### 8. UI

| Skill | Load when |
| --- | --- |
| `impeccable` | Design, critique, polish, or harden a frontend interface (UI copy goes through `humanizer`) |
| `ui-ux-pro-max` | UI/UX design intelligence: design systems, a11y, typography, color (use its scripts, never read its data files) |

### 9. Memory, Docs, Writing, Session

| Skill | Load when |
| --- | --- |
| `retro` / `meditate` | Session retrospective / prune and promote repo memory |
| `markdown-rules` | Creating or editing any Markdown file |
| `writing-for-agents` | Editing skills, AGENTS.md, or CLAUDE.md |
| `context7` | Current library/framework docs via `npx ctx7` (auto-loads) |
| `research` | Research a question from primary sources into a repo Markdown file |
| `writing-fragments` / `writing-beats` / `writing-shape` | Prose writing: explore, sequence, shape |
| `teach` | Teach the user a concept |
| `handoff` / `claude-handoff` | Hand work to another agent (doc / background agent) |
| `chief-of-staff` | Delegate to subagents and keep a dated wiki |
| `caveman` | Default chat voice (on per AGENTS.md); `/caveman` re-enables after "normal mode" |
| `ultracave` / `megacave` | Max-compression / Classical Chinese caveman variants |
| `humanizer` | Strip AI-writing tells (auto-loads for docs, PR/commit bodies, and UI copy; embedded mode) |
| `wait-what` | Last message did not land; re-pitch it |
| `using-superpowers` | Superseded by this router; do not load |
