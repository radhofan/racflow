<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Feature Tasks: Feature Name

Feature slug: `<slug>`
Spec: `SPEC.md`
Plan: `PLAN.md`

Vertical tracer-bullet tickets with explicit blocking edges and disjoint file ownership. Parallel worker subagents may run concurrently only on tickets whose Owned Files do not overlap, and only the parent session updates this file.

## Ticket Graph

| Ticket | Status | Blocked By | Owned Files (disjoint)<img width="320" height="0"> |
|---|---|---|---|
| `T1` | Todo | None | `path/to/file_a` |
| `T2` | Todo | `T1` | `path/to/file_b` |

## T1: First Vertical Slice

- Scope: exact behavior delivered.
- Owned files: list every file T1 is allowed to create or edit.
- Acceptance criteria: observable result.
- Verification command: exact lint, typecheck, or test command.
- Manual check: what the user verifies if automated coverage is partial.

## Completed

Move tickets here only after acceptance criteria and fresh verification pass with literal command output. Record skipped checks or residual risks honestly.
