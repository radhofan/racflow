<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Feature Workspaces

Every Case D (`Architectural`) feature gets its own isolated folder here (`docs/features/<slug>/`, using a short kebab-case slug such as `real-session-history`). Separating features into their own folders prevents filename collisions when working on multiple features or running parallel subagents.

## Per-Feature Files

| File | Created in | Purpose |
|---|---|---|
| `ORIGIN.md` | Step 0 (Capture) | verbatim original request plus the `R1..Rn` requirement ledger; append-only, the source of truth every later step is measured against |
| `SPEC.md` | Step 2 (`/to-spec`) | requirement coverage (every `R` ID: In Scope, or approved Deferred/Dropped), existing capability inventory, verification surface, decisions, test seams, and acceptance criteria |
| `PLAN.md` | Step 2 + Step 3 | implementation plan (files, diff sketch, risks, verification) plus red-team verdict and ORIGIN -> SPEC drift check |
| `TASKS.md` | Step 4 (`/to-tickets`) | vertical tracer-bullet tickets (`T0` harness when needed, `T1`, `T2`) with status (`Todo`/`Built`/`Verified`/`Blocked`), covered `R` IDs, required proof level, disjoint Owned Files, and Shared Touchpoints |
| `wayfinder/MAP.md` | Optional (`/wayfinder`) | live route of open questions for huge multi-session fog |
| `wayfinder/ANSWERS.md` | Optional (`/wayfinder`) | resolved decision records linked from `MAP.md` |

Copy `_template/` to `docs/features/<slug>/` (or let Step 0 and Step 2 create the folder) and register the slug in `docs/ROADMAP.md`. Never edit `_template/` for a real feature.

## Traceability Gate

```bash
bash .agents/skills/case-d/scripts/check-traceability.sh docs/features/<slug>                 # spec or tasks stage (auto)
bash .agents/skills/case-d/scripts/check-traceability.sh docs/features/<slug> --stage audit   # before commit
```

The gate fails when an `R` ID from `ORIGIN.md` is missing from `SPEC.md`, when a scope cut or deprecated capability has no user approval, when an `In Scope` requirement has no ticket, when a runtime criterion has no harness or harness ticket, or when a ticket is `Verified` without literal proof. A Case D step never hands off while the gate fails.
