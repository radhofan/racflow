---
name: case-a
description: Case A (Quick) — merged Spike + Bounded. Use for a quick question, feasibility probe, or an isolated non-breaking fix/small change in 1 to 3 named files. Answer or apply the smallest surgical edit, verify with fresh output, no feature folder and no approval round-trip.
disable-model-invocation: true
---

# case-a (Quick: Probe or Surgical Fix)

Use `/case-a` (or route here automatically) when the task is either:

- **Probe:** a question, investigation, or feasibility check, or
- **Surgical fix:** a bugfix or small additive change in **1 to 3 named files** that is non-breaking.

If the task grows past that (more than 3 files, unnamed files, a schema/API/contract change, or a root cause you cannot see yet), stop and re-route: `/case-c` (Propose & Fix), `/case-b` (Fast Ship), or `/case-d` (Architectural).

## Probe

1. Use CodeGraph (`codegraph_explore` / `codegraph explore "<query>"`) when `.codegraph/` exists, or `/how` / `/why`, or one cheap probe command.
2. Answer in 2 to 3 sentences: the finding, then the recommendation. Link files.

## Surgical Fix

1. Read the target code and `docs/GOTCHAS.md`. Act on the best interpretation; do not ask clarifying questions unless the request is genuinely ambiguous.
2. Propose in chat first **only** if the change alters a public API contract, database schema, migration, or financial logic; otherwise go straight to the edit.
3. Apply the smallest surgical edit. Never reformat or refactor adjacent code.
4. Verify with fresh command output (test, lint, typecheck, or a reproduction). State the proof level reached: `Source changed`, `Automated checks pass`, or `Runtime verified`. Say "fixed" only at the level the bug actually lives on (a running-app bug needs `Runtime verified`, or an explicit `Could not verify` with the exact manual check).
5. Update any doc the change makes outdated. Close with a Conventional Commits v1.0.0 message. Never run git write commands.
