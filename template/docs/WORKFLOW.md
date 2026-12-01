<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Daily Workflow Playbook

Quick reference for working with AI agents in this repository. Built around the inverted **Trust Pyramid** (*Codebase -> Static Analysis -> Verification -> Prose -> Human Review*): push recurring fixes UP the pyramid into types, lints, and tests instead of bloating prose. Every Case C (`Architectural`) feature lives in its own isolated folder (`docs/features/<slug>/`, or `docs/docs/features/<slug>/` in Kedro repos) so multiple features and subagents never collide.

## Pick Your Flow by Task Size

| Case | When to use | What you do |
|---|---|---|
| Case A: `Spike` | quick question, feasibility check, or probe | ask normally (agent uses CodeGraph / `/how` / `/why`) and answers in 2 to 3 sentences |
| Case B: `Bounded` | bugfix or small change in 1 to 3 named files, non-breaking | ask normally or run `/poteto-mode`; agent reads `GOTCHAS.md`, makes a surgical edit, runs checks, and pastes real output |
| Case C: `Architectural` | new feature, >3 files, unnamed files, schema, API, or breaking change (interactive alignment) | pick a `<slug>` and follow the 7-step flow below; agent stops for plan approval before coding |
| Case D: `Autonomous Fast-Track` | Case C scope when you want blazing speed & zero back-and-forth (`"Case D"`, `/fast-ship`, `"just build it"`) | agent silently harvests repo context to fill missing gaps, self-red-teams internally, builds + verifies end-to-end without pausing, and reports `Assumptions Made` |

## Ready-to-Paste Case D Prompt (Blazing-Fast Autonomous Delivery)

`/fast-ship` — Case D (no back and forth). Describe the outcome you want. Fill any missing context from `AGENTS.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`, `adr/`, and CodeGraph neighbors. Do not stop to ask clarifying questions or plan approval unless hitting an irreversible destructive/financial/dependency one-way door. Build cleanly, run `/unslop` and all allowed verification checks, paste literal output, list `Assumptions Made`, and give a Conventional Commits v1.0.0 message.

## Case C: Feature-Scoped 7-Step Flow

> [!IMPORTANT]
> **Mandatory Step-Handoff Rule:** At the end of EVERY Case C step (Steps 1–6), the agent MUST close with a `Next Step (Copy-Paste)` block stating the next step, whether to stay in the current chat or open a **FRESH chat**, and a fenced ready-to-paste prompt with the real `<slug>`, `<docs>`, and ticket ID (`T1`, `T2`, ...) already filled in. Type `/im-lost` anytime to auto-detect your current step from disk and get the exact copy-paste prompt.

| Step | Chat | Command or Prompt | Artifact Written |
|---|---|---|---|
| 1. Align | Chat 1 (Planning) | `/grill-with-docs` + `/architect` (or `/wayfinder`, `/arena`) | picks `<slug>`, registers in `ROADMAP.md`, updates `GLOSSARY.md` and cross-cutting `adr/` |
| 2. Spec and Plan | Chat 1 (same chat) | `/to-spec` + `prompts/planning.md` (+ `formal-spec-check` for critical state machines) | writes `features/<slug>/SPEC.md` and `features/<slug>/PLAN.md`, stops for approval |
| 3. Red-Team Plan | Chat 2 (Fresh chat) | `prompts/critical-plan-review.md` | audits `features/<slug>/SPEC.md` and `PLAN.md` against real code and `GOTCHAS.md` |
| 4. Slice | Chat 1 (Planning) | `/to-tickets` (only if multi-session) | writes `features/<slug>/TASKS.md` with blockers and disjoint Owned Files per ticket |
| 5. Build | Chat 3 (Fresh per ticket) | `/implement` or `/tdd` + `property-based-testing`, then `/unslop` | builds one ticket (`T1`, `T2`) strictly inside its Owned Files with fresh checks |
| 6. Audit | Chat 4 (Fresh chat) | `/code-review` + `/blast-radius` + `/interrogate` + `prompts/production-readiness-review.md` | read-only diff audit, Tier 1–3 verification, literal output, `Could not verify`, Conventional Commit message |
| 7. Close Loop | Build chat (before clear) | `/retro` + `/meditate` | promotes repeat prose traps UP the Trust Pyramid into code/lints/tests; prunes stale `GOTCHAS.md` |

## Ready-to-Paste Case C Prompts

Replace `<slug>` with your short kebab-case feature name (for example `real-session-history`) and `<docs>` with `docs` (or `docs/docs` in Kedro repos).

### 1. Step 1: Align (Chat 1)

`/grill-with-docs` — Feature slug: `<slug>`. Describe the goal and target files. Use `/architect` to shape clean boundaries and illegal-state-preventing types. Register `<slug>` in `<docs>/ROADMAP.md`, update `<docs>/GLOSSARY.md`, and record only cross-cutting decisions in `<docs>/adr/`. Do not edit implementation code.

### 2. Step 2: Spec and Plan (Chat 1, same chat)

`/to-spec` — Feature slug: `<slug>`. Turn our aligned decisions into `<docs>/features/<slug>/SPEC.md` (including key invariants and test seams) and write the full implementation plan in `<docs>/features/<slug>/PLAN.md` following `<docs>/prompts/planning.md`. Stop once both files are written and wait for my approval. Do not touch implementation files.

### 3. Step 3: Red-Team Plan (Chat 2, fresh chat)

Read `<docs>/prompts/critical-plan-review.md` and follow it strictly to red-team `<docs>/features/<slug>/SPEC.md` and `<docs>/features/<slug>/PLAN.md` against the real codebase and `<docs>/GOTCHAS.md`. Do not write implementation code.

After reviewing findings, paste the accepted Critical and Major fixes back into Chat 1: incorporate these findings into `<docs>/features/<slug>/SPEC.md` and `<docs>/features/<slug>/PLAN.md`, log the verdict in `PLAN.md`, and confirm readiness to slice.

### 4. Step 4: Slice (Chat 1, only if multi-session)

`/to-tickets` — Feature slug: `<slug>`. Split `<docs>/features/<slug>/SPEC.md` and `PLAN.md` into vertical tracer-bullet tickets saved in `<docs>/features/<slug>/TASKS.md` with explicit blocking edges, disjoint Owned Files per ticket, and verification commands.

### 5. Step 5: Build (Chat 3, fresh chat per ticket)

`/implement` (or `/tdd`) — Execute Ticket `T1` from `<docs>/features/<slug>/TASKS.md` following `<docs>/features/<slug>/SPEC.md`, `PLAN.md`, and `AGENTS.md`. Add property-based tests (`property-based-testing`) for critical invariants, run `/unslop`, stay strictly inside `T1`'s Owned Files, do not add unapproved dependencies, and paste literal verification output before finishing.

### 6. Step 6: Audit (Chat 4, fresh chat before you commit)

`/code-review` — Run a full pre-commit audit using `/blast-radius`, `/interrogate`, and `<docs>/prompts/production-readiness-review.md` against `<docs>/features/<slug>/SPEC.md`, `<docs>/features/<slug>/TASKS.md`, `AGENTS.md`, `<docs>/GOTCHAS.md`, and `MARKDOWN_RULES.md`. Run `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep`, `codeql`, `osv-scanner`, `gitleaks`, paired with `security-audit`), fix any confirmed vulnerabilities, use read-only git commands only, paste literal check output, end with `Could not verify`, and provide a **Conventional Commits v1.0.0** commit message.

### 7. Step 7: Close the Loop (before clearing build chat)

`/retro` + `/meditate` — Review what slowed us down or failed repeatedly in this session. Push recurring traps UP the Trust Pyramid into types, lints, or tests, prune stale prose from `<docs>/GOTCHAS.md`, and append only truly non-automatable traps.

## Conventional Commits v1.0.0 (Mandatory)

Whenever you explicitly instruct an AI agent to commit or push — or whenever it drafts a commit message or PR title — it MUST follow `https://www.conventionalcommits.org/en/v1.0.0/`:

```text
<type>[optional scope][!]: <imperative lowercase description>

[optional body explaining why]

[optional footer(s), e.g. BREAKING CHANGE: ...]
```

Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.

## Command Cheat Sheet

| Situation | Command to type |
|---|---|
| Lost or unsure what to do / which skill exists | `/im-lost` (universal router) or `/poteto-mode` (goal-driven playbooks) |
| Blazing-fast multi-file build with zero back-and-forth | `/fast-ship` (Case D autonomous mode — auto-fills gaps + reports `Assumptions Made`) |
| Locate symbols or call paths before grep/find | `codegraph_explore` MCP or `codegraph explore "<query>"` |
| Understand a subsystem or trace git/ADR history | `/how` (or `/how --critique`) and `/why` |
| Design boundaries or bakeoff 2–3 architectures | `/architect` and `/arena` |
| Starting a Case C feature | `/grill-with-docs` -> `/to-spec` -> `/to-tickets` |
| Build a ticket or behavior test-first | `/implement` or `/tdd` + `property-based-testing` |
| Strip AI boilerplate / redundant comments | `/unslop` |
| Stubborn bug or perf/ML metric regression | `/diagnosing-bugs`, `systematic-debugging`, `benchmark-checklist` |
| Pre-commit audit & hidden caller impact | `/code-review`, `/blast-radius`, `/interrogate`, `production-readiness-review` |
| Tier 1 security scan (SAST + SCA + Secrets) | `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` + `security-audit` |
| Tier 2/3 verification (API fuzz, E2E, Formal, Mutation) | `dynamic-verify`, `formal-spec-check`, `mutation-testing` |
| Frontend UI design, polish, or critique | `ui-ux-pro-max` and `impeccable` |
| Write or review `README.md` | read `README_GUIDE.md` + `markdown-rules` |
| Prune bloated `GOTCHAS.md` & push fixes UP the pyramid | `/retro` and `/meditate` |
| Switch harness or move to a fresh directory | `/handoff` |
