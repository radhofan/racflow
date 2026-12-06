---
name: arena
description: Competitive bakeoff for hard design or implementation choices — spawns 2 to 3 isolated subagents to propose competing approaches on the same brief and runs a blind cross-judge to pick the cleanest shape. Adapted from Lauren Tan (@poteto) pstack (MIT).
disable-model-invocation: true
---

# arena

When a hard architecture, algorithm, or refactoring decision has multiple plausible shapes (and you don't want an agent anchored on its first idea), run `/arena` to generate competing proposals in isolation and judge them objectively.

## Strict Safety Boundaries

- **Read-only git only.** Never create git branches or git worktrees during `/arena`. Competitors produce self-contained design briefs or isolated code sketches in text (or scratch files outside the repo if approved) — never mutate the repo's tracked source files concurrently.
- **Keep it bounded.** Use 2 or 3 competitors max (not 6). Use only when the design trade-off genuinely matters (Case D / non-trivial subsystem).

## Workflow

### 1. Define the Brief & Rubric First
Write down before spawning any subagent:
- **Problem statement & real files involved** (pulled via CodeGraph / reads).
- **Non-negotiable constraints** (`AGENTS.md` architecture, existing callers, performance/security limits).
- **Explicit scoring rubric** (e.g., module depth / simplicity, blast radius, test seam clarity, failure safety, YAGNI discipline).

### 2. Spawn 2–3 Isolated Competitors in Parallel
Give each subagent the exact same brief plus a distinct design bias so they explore genuinely different parts of the solution space:
- **Candidate A (Minimal / Ponytail):** smallest possible surgical change using existing primitives.
- **Candidate B (Deep Module):** cleanest interface boundary hiding complexity behind a single deep seam.
- **Candidate C (Optional — Alternative Paradigm):** e.g., event-driven / state-machine / schema-first approach.

Require each candidate to output: exact files touched, public interface / types, edge-case handling, test seam, and what it deliberately leaves out.

### 3. Blind Cross-Judge
Spawn one fresh judge subagent (with zero knowledge of which candidate had which label, labeled `Option 1`, `Option 2`, `Option 3`) and score every candidate against the rubric and real source files.

### 4. Present the Verdict to the User
Output:
1. **Scorecard table** (criteria x candidates).
2. **Winner & concrete rationale** (plus any single best idea worth borrowing from a runner-up).
3. **Wait for user approval** before implementing the winning design.
