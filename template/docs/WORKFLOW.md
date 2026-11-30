<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Daily Workflow Playbook

Quick reference for working with AI agents in this repository. Every Case C (`Architectural`) feature lives in its own isolated folder (`docs/features/<slug>/`, or `docs/docs/features/<slug>/` in Kedro repos) so multiple features and subagents never overwrite each other's files.

## Pick Your Flow by Task Size

| Case | When to use<img width="300" height="0"> | What you do |
|---|---|---|
| Case A: `Spike` | quick question, feasibility check, or probe | ask normally; agent runs 1 cheap check and answers in 2 to 3 sentences |
| Case B: `Bounded` | bugfix or small change in 1 to 3 named files, non-breaking | ask normally; agent reads `GOTCHAS.md`, makes a surgical edit, runs checks, and pastes real output |
| Case C: `Architectural` | new feature, >3 files, unnamed files, schema, API, or breaking change | pick a `<slug>` and follow the 7-step flow below; never jump straight to coding |

## Case C: Feature-Scoped 7-Step Flow

| Step | Chat | Command or Prompt<img width="260" height="0"> | Artifact Written |
|---|---|---|---|
| 1. Align | Chat 1 (Planning) | `/grill-with-docs` (or `/wayfinder` for huge fog) | picks `<slug>`, registers in `ROADMAP.md`, updates `GLOSSARY.md` and cross-cutting `adr/` |
| 2. Spec and Plan | Chat 1 (same chat) | `/to-spec` + `prompts/planning.md` | writes `features/<slug>/SPEC.md` and `features/<slug>/PLAN.md`, stops for approval |
| 3. Red-Team Plan | Chat 2 (Fresh chat) | `prompts/critical-plan-review.md` | audits `features/<slug>/SPEC.md` and `PLAN.md` against real code and `GOTCHAS.md` |
| 4. Slice | Chat 1 (Planning) | `/to-tickets` (only if multi-session) | writes `features/<slug>/TASKS.md` with blockers and disjoint Owned Files per ticket |
| 5. Build | Chat 3 (Fresh per ticket) | `/implement` or `/tdd` | builds one ticket (`T1`, `T2`) strictly inside its Owned Files with fresh checks |
| 6. Audit | Chat 4 (Fresh chat) | `/code-review` + `prompts/production-readiness-review.md` | read-only git diff audit against `features/<slug>/SPEC.md`, literal output, `Could not verify` |
| 7. Close Loop | Build chat (before clear) | `/retro` | tightens rules or checks; appends any mistake repeated twice to `GOTCHAS.md` |

## Ready-to-Paste Case C Prompts

Replace `<slug>` with your short kebab-case feature name (for example `real-session-history`) and `<docs>` with `docs` (or `docs/docs` in Kedro repos).

### 1. Step 1: Align (Chat 1)

`/grill-with-docs` — Feature slug: `<slug>`. Describe the goal and target files. Interview me to resolve design, data, and edge-case trade-offs before we spec anything. Register `<slug>` in `<docs>/ROADMAP.md`, update `<docs>/GLOSSARY.md`, and record only cross-cutting decisions in `<docs>/adr/` (keep feature-local decisions for `<docs>/features/<slug>/SPEC.md`). Do not edit implementation code.

### 2. Step 2: Spec and Plan (Chat 1, same chat)

`/to-spec` — Feature slug: `<slug>`. Turn our aligned decisions into `<docs>/features/<slug>/SPEC.md` and write the full implementation plan in `<docs>/features/<slug>/PLAN.md` following `<docs>/prompts/planning.md`. Stop once both files are written and wait for my approval. Do not touch implementation files.

### 3. Step 3: Red-Team Plan (Chat 2, fresh chat)

Read `<docs>/prompts/critical-plan-review.md` and follow it strictly to red-team `<docs>/features/<slug>/SPEC.md` and `<docs>/features/<slug>/PLAN.md` against the real codebase and `<docs>/GOTCHAS.md`. Do not write implementation code.

After reviewing findings, paste the accepted Critical and Major fixes back into Chat 1: incorporate these findings into `<docs>/features/<slug>/SPEC.md` and `<docs>/features/<slug>/PLAN.md`, log the verdict in `PLAN.md`, and confirm readiness to slice.

### 4. Step 4: Slice (Chat 1, only if multi-session)

`/to-tickets` — Feature slug: `<slug>`. Split `<docs>/features/<slug>/SPEC.md` and `PLAN.md` into vertical tracer-bullet tickets saved in `<docs>/features/<slug>/TASKS.md` with explicit blocking edges, disjoint Owned Files per ticket, and verification commands.

### 5. Step 5: Build (Chat 3, fresh chat per ticket)

`/implement` (or `/tdd`) — Execute Ticket `T1` from `<docs>/features/<slug>/TASKS.md` following `<docs>/features/<slug>/SPEC.md`, `PLAN.md`, and `AGENTS.md`. Stay strictly inside `T1`'s Owned Files, do not add unapproved dependencies, and paste literal verification output before finishing.

### 6. Step 6: Audit (Chat 4, fresh chat before you commit)

`/code-review` — Run a full pre-commit audit following `<docs>/prompts/production-readiness-review.md` against `<docs>/features/<slug>/SPEC.md`, `<docs>/features/<slug>/TASKS.md`, `AGENTS.md`, `<docs>/GOTCHAS.md`, and `MARKDOWN_RULES.md`. Run `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep` + `codeql`, paired with `security-audit`), fix any confirmed vulnerabilities, use read-only git commands only, paste literal check output, and end with a `Could not verify` section.

### 7. Step 7: Close the Loop (optional, before clearing build chat)

`/retro` — Review what slowed us down or failed repeatedly in this session. If any mistake happened more than once, propose one concrete bullet to add to `<docs>/GOTCHAS.md`.

## Multi-Feature and Multi-Subagent Rules

- Multiple features run cleanly in parallel because every feature stays inside its own `<docs>/features/<slug>/` folder and tracks its status in `<docs>/ROADMAP.md`.
- Parallel worker subagents on the same feature run concurrently only on tickets whose Owned Files in `TASKS.md` do not overlap.
- Worker subagents NEVER edit shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); only the parent session updates shared docs after workers finish.

## Command Cheat Sheet

| Situation | Command to type<img width="320" height="0"> |
|---|---|
| Lost or unsure what to do / which skill exists | `/im-lost` (scans all skills in this repo; or `/ask-matt` for Matt's flow) |
| Locate symbols or call paths before grep/find | `codegraph_explore` MCP or `codegraph explore "<query>"` |
| Refresh CodeGraph index after big edits | `codegraph sync` |
| Starting a feature or non-trivial change | `/grill-with-docs` |
| Huge unclear multi-session idea | `/wayfinder` |
| Need throwaway code to test a UI or logic idea | `/prototype` |
| Turn conversation into a feature spec | `/to-spec` |
| Split feature spec into vertical tickets | `/to-tickets` |
| Build a ticket or behavior test-first | `/implement` or `/tdd` |
| Stubborn bug or regression | `/diagnosing-bugs` or `systematic-debugging` |
| Audit diff before you commit | `/code-review` or `production-readiness-review` |
| Run Semgrep and CodeQL security scan and fix vulnerabilities | `security-sast-fix` (`bash .agents/skills/security-sast-fix/scripts/security-scan.sh .`) + `security-audit` |
| Design, polish, or critique frontend UI | `ui-ux-pro-max` and `impeccable` |
| Write or review `README.md` | read `README_GUIDE.md` + `markdown-rules` |
| Codebase getting messy | `/improve-codebase-architecture` |
| Switch harness or move to a fresh directory | `/handoff` |
| Agent explanation did not land | `/wait-what` |
| Improve rules and checks after a session | `/retro` |
