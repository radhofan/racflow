<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Feature Workspaces

Every Case C (`Architectural`) feature gets its own isolated folder here (`docs/features/<slug>/`, using a short kebab-case slug such as `real-session-history`). Separating features into their own folders prevents filename collisions when working on multiple features or running parallel subagents.

## Per-Feature Files

| File | Created in | Purpose<img width="380" height="0"> |
|---|---|---|
| `SPEC.md` | Step 2 (`/to-spec`) | requirements, feature-local decisions, test seams, non-goals, and acceptance criteria |
| `PLAN.md` | Step 2 + Step 3 | implementation plan (files, diff sketch, risks, verification) plus red-team verdict |
| `TASKS.md` | Step 4 (`/to-tickets`) | vertical tracer-bullet tickets (`T1`, `T2`) with explicit disjoint file ownership and blockers |
| `wayfinder/MAP.md` | Optional (`/wayfinder`) | live route of open questions for huge multi-session fog |
| `wayfinder/ANSWERS.md` | Optional (`/wayfinder`) | resolved decision records linked from `MAP.md` |

Copy `_template/` to `docs/features/<slug>/` (or let Step 1 and Step 2 create the folder) and register the slug in `docs/ROADMAP.md`. Never edit `_template/` for a real feature.
