<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Daily Workflow Playbook

Quick reference for working with AI agents in this repository. Keep this file open whenever you are unsure which step or command comes next.

## Pick Your Flow by Task Size

| Case | When to use<img width="300" height="0"> | What you do |
|---|---|---|
| Case A: `Spike` | quick question, feasibility check, or probe | ask normally; agent runs 1 cheap check and answers in 2 to 3 sentences |
| Case B: `Bounded` | bugfix or small change in 1 to 3 named files, non-breaking | ask normally; agent reads `docs/GOTCHAS.md`, makes a surgical edit, runs checks, and pastes real output |
| Case C: `Architectural` | new feature, >3 files, unnamed files, schema, API, or breaking change | follow the 6-step Idea-to-Ship flow below; never jump straight to coding |

## Case C: Idea-to-Ship 6-Step Flow

| Step | Chat | What to type or run<img width="260" height="0"> | What happens |
|---|---|---|---|
| 1. Align | Same chat | `/grill-with-docs` (or `/wayfinder` if huge and foggy) | agent interviews you, updates `docs/GLOSSARY.md` and `docs/adr/` |
| 2. Spec and Plan | Same chat | `/to-spec` + `docs/prompts/planning.md` | agent writes `docs/SPEC.md` and plan with test seams, then stops for approval |
| 3. Red-Team Plan | Fresh chat | paste plan + `docs/prompts/critical-plan-review.md` | independent review catches bugs, edge cases, and over-engineering before code |
| 4. Slice (if big) | Planning chat | `/to-tickets` | splits spec into small vertical tracer-bullet tickets with blocking edges |
| 5. Build | Fresh chat per ticket | `/implement` (or `/tdd` for one behavior) | red -> green -> refactor slices; switches to `systematic-debugging` on failure |
| 6. Audit | Fresh chat | `/code-review` + `docs/prompts/production-readiness-review.md` | read-only git diff audit, literal check output, and `Could not verify` list before you commit |

After a hard session, run `/retro` before clearing the chat. Add any mistake an agent repeats twice to `docs/GOTCHAS.md`.

## Command Cheat Sheet

| Situation | Command to type<img width="320" height="0"> |
|---|---|
| Don't know which skill or step fits | `/ask-matt` |
| Starting a feature or non-trivial change | `/grill-with-docs` |
| Huge unclear multi-session idea | `/wayfinder` |
| Need throwaway code to test a UI or logic idea | `/prototype` |
| Turn conversation into a spec | `/to-spec` |
| Split spec into vertical tickets | `/to-tickets` |
| Build a ticket or behavior test-first | `/implement` or `/tdd` |
| Stubborn bug or regression | `/diagnosing-bugs` or `systematic-debugging` |
| Audit diff before you commit | `/code-review` or `production-readiness-review` |
| Codebase getting messy | `/improve-codebase-architecture` |
| Switch harness or move to a fresh directory | `/handoff` |
| Agent explanation did not land | `/wait-what` |
| Improve rules and checks after a session | `/retro` |
