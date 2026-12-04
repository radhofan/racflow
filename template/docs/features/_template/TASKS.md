<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Feature Tasks: Feature Name

Feature slug: `<slug>`
Origin: `ORIGIN.md`
Spec: `SPEC.md`
Plan: `PLAN.md`

Vertical tracer-bullet tickets with explicit blocking edges and disjoint file ownership. Parallel worker subagents may run concurrently only on tickets whose Owned Files do not overlap, and only the parent session updates this file.

## Ticket Rules

- **Status:** `Todo` -> `Built` (code + automated checks green) -> `Verified` (every exit check at the required proof level passed, with literal output under `- Proof:`). A ticket that cannot be verified is `Blocked (unblock: Tn)`, and `Tn` is a real ticket that removes the blocker (for example a verification harness).
- **Covers:** every `In Scope` `R` ID from `SPEC.md` is covered by at least one ticket.
- **Required Proof:** `automated` (tests, lint, typecheck) or `runtime` (the real running surface, through the harness named in `SPEC.md` `Verification Surface`).
- **Shared Touchpoints:** registration files that several tickets must append to (route tables, command registries, `mod.rs`, `lib.rs`). Declared here so builds never stop mid-ticket to ask for permission.
- **Harness first:** if any `SPEC.md` `Verification Surface` row says `No (T0)`, `T0` builds that harness before the feature tickets.
- Run `bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug>` after editing this file. Handoff is blocked while it fails.

## Ticket Graph

| Ticket | Status | Blocked By | Owned Files (disjoint) | Shared Touchpoints | Covers | Required Proof |
|---|---|---|---|---|---|---|
| T1 | Todo | None | `path/to/file_a` | - | R1 | automated |
| T2 | Todo | T1 | `path/to/file_b` | `src/registry.ts` | R3 | runtime |

## T1: First Vertical Slice

- Scope: exact behavior delivered.
- Covers: R1.
- Owned files: every file T1 may create or edit.
- Acceptance criteria: observable result (AC IDs from `SPEC.md`).
- Exit checks: exact commands at the required proof level.
- Proof: Pending

## T2: Second Vertical Slice

- Scope: exact behavior delivered.
- Covers: R3.
- Owned files: every file T2 may create or edit.
- Acceptance criteria: observable result (AC IDs from `SPEC.md`).
- Exit checks: exact commands at the required proof level.
- Proof: Pending
