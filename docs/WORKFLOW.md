<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# AI Coding Workflow

End-to-end engineering flow combining Radhofan's repository rules, Matt Pocock's AI Hero main flow, Vaibhav's three-stage fresh-context review workflow with Superpowers and Ponytail engineering constraints, and Chris Titus Tech's planning documents and validation gates.

## Lifecycle Routing

Every task starts by sizing the real diff, not how small the task feels.

| Size | Definition<img width="320" height="0"> | Process |
|---|---|---|
| `Spike` | feasibility check or quick investigation | run 1 cheap probe command or read target files, report in 2 to 3 sentences |
| `Bounded` | 1 to 3 named files, non-breaking fix or small enhancement | read `docs/GOTCHAS.md`, apply surgical fix, run fresh verification, paste output |
| `Architectural` | more than 3 files, unnamed files, new subsystem, schema or API change | run the full Idea-to-Ship main flow below |

## Idea-to-Ship Main Flow

### 1. Align and Shape

Start in the working directory with `/grill-with-docs` (or `/grill-me` outside a repo). Confirm a short kebab-case feature `<slug>` (for example `real-session-history`) and register it in `docs/ROADMAP.md` under Active Features. The agent interviews you across every branch of the design tree, updates `docs/GLOSSARY.md` with shared domain terms, keeps feature-local decisions for `docs/features/<slug>/SPEC.md`, and records only cross-cutting repo-wide trade-offs in `docs/adr/` (checking existing numbers first).

When a question needs runnable code to decide (state transitions or UI options), detour with `/handoff` -> `/prototype` -> `/handoff` back to the main thread. When a feature is too foggy to fit in one session, start with `/wayfinder` inside `docs/features/<slug>/wayfinder/` (`MAP.md` and `ANSWERS.md`).

### 2. Spec and Plan

Once every open question is settled, synthesize the conversation into `docs/features/<slug>/SPEC.md` (requirements, test seams, acceptance criteria) with `/to-spec` and write the concrete implementation plan in `docs/features/<slug>/PLAN.md` following `prompts/planning.md`. The agent inspects real files and `docs/GOTCHAS.md`, names test seams and verification commands, and stops for explicit user approval before writing any implementation code.

### 3. Critical Plan Review

Open a fresh chat or subagent (ideally on a second model) and run `prompts/critical-plan-review.md` targeting `docs/features/<slug>/SPEC.md` and `docs/features/<slug>/PLAN.md` against the actual source files and `docs/GOTCHAS.md`. The reviewer returns a verdict, severity-ranked findings grounded in real code, a YAGNI brake against speculative abstractions, and a corrected plan. Log accepted mitigations and verdict in `docs/features/<slug>/PLAN.md`.

### 4. Slice into Vertical Tickets

If the build spans multiple sessions or exceeds the smart zone (~150k tokens), run `/to-tickets` to write `docs/features/<slug>/TASKS.md` with small vertical tracer-bullet tickets (`T1`, `T2`), explicit blocking edges, and disjoint Owned Files per ticket. Keep steps 1 through 4 in one unbroken context window so grilling, spec, and ticket slicing share the exact primary reasoning.

### 5. Build with TDD and Ponytail Discipline

Work one vertical slice at a time with `/implement` (or `/implement-spec` for parallel subagents across unblocked tickets with disjoint Owned Files) driving `/tdd` (`test-driven-development`: red -> green -> refactor) at the agreed test seams. Worker subagents edit only their assigned code and test files and NEVER concurrently edit shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); the parent session updates shared docs after workers finish. Follow the Ponytail ladder: YAGNI -> existing codebase utilities -> standard library -> native platform APIs -> installed dependencies -> minimum surgical code.

When a test or check fails, stop speculative edits immediately and switch to `diagnosing-bugs` or `systematic-debugging`: reproduce the failure cleanly, form one hypothesis, apply the smallest fix, and re-verify.

### 6. Independent Diff-Grounded Audit

Before you commit or deploy, open a fresh chat or subagent and run `/code-review` (two-axis Standards + Spec review) plus `prompts/production-readiness-review.md` (`production-readiness-review` or `pr-readiness`) against `docs/features/<slug>/SPEC.md` and `TASKS.md`. The reviewer uses read-only git inspection (`git status`, `git diff`, `git diff --cached`, plus reading every untracked file), runs allowed checks, checks one nearby behavior for regressions, pastes literal output or `BLOCKED`, and closes with a `Could not verify` section.

### 7. Retrospective and Repo Memory

After a hard session or one that went sideways, run `/retro` before clearing the session so environment gaps become deterministic checks or tighter rules. Add any mistake an agent repeats twice to `docs/GOTCHAS.md` and mark `<slug>` as `Done` in `docs/ROADMAP.md` when shipped.

## Context Hygiene and Phase Boundaries

At the end of each phase (never mid-phase), decide how to transition using Matt Pocock's phase-boundary order:

| Order | Move<img width="150" height="0"> | When to use |
|---|---|---|
| 1 | Continue | the next phase needs this session as a primary source and enough smart-zone budget remains (~150k tokens) |
| 2 | `/clear` | everything in this session is disposable (for example between self-contained tickets) |
| 3 | `/handoff` | moving to a different agent harness, another repo or directory, a colleague, or a forked side task |
| 4 | Subagent | tightly scoped work that can run away from the keyboard, such as diff review or research |
| 5 | `/compact` | relevant context in the same harness when approaching the smart-zone limit; always pass focus instructions |

## Strict Repository Boundaries

- CodeGraph first: every project initialized or upgraded via `scripts/init-project.sh` installs `@colbymchenry/codegraph` (if missing) and initializes or syncs `.codegraph/` (`--local-only`, kept out of git). Agents reach for `codegraph_explore` (MCP) or `codegraph explore "<query>"` before `grep`/`find` when navigating code.
- Read-only git only (`git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git branch --show-current`). NEVER run git write commands and NEVER run `git restore`.
- Replace major UI by moving old files to `deprecated/` (or `src/_unused/`) first; never delete replaced UI code.
- Update `README.md` and affected `docs/` files in the same task and verify `MARKDOWN_RULES.md` compliance.
- `AGENTS.md` overrides every skill whenever an upstream skill suggests global installation or git mutations.
