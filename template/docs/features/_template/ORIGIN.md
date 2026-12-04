<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Feature Origin: Feature Name

Feature slug: `<slug>`
Captured: `<YYYY-MM-DD>` (Case D Step 0)

Source of truth for what the user asked for, written before alignment narrows anything. `SPEC.md`, `TASKS.md`, the Step 3 red-team, and the Step 6 audit are all measured against this file, not only against `SPEC.md`.

## Rules

- Paste the original request **verbatim** below: chat messages, proposal tables, linked docs, and descriptions of screenshots. Do not summarize, reorder, or "clean up" the wording.
- This file is **append-only** after capture. Never edit or delete the verbatim text or a ledger row. New asks go into a dated `Addendum` section with new `R` IDs.
- Every promised item becomes one ledger row: each bullet, each proposal-table row, each "and also", and each existing capability the user expects to keep.
- Scope cuts happen only in `SPEC.md` `Requirement Coverage`, with explicit user approval. `scripts/check-traceability.sh` blocks every handoff when an `R` ID is missing or cut without approval.

## Original Request (Verbatim)

```text
Paste the user's original request and any proposal it references here, unchanged.
```

## Requirement Ledger

| ID | Requirement | Source |
|---|---|---|
| R1 | One promised item, phrased as close to the user's words as possible | Original request |
| R2 | Next promised item (one row per proposal-table row) | Proposal table, row 2 |
| R3 | An existing capability the user expects to keep | Original request |

## Addenda

When the user adds scope later, append a dated section here (`### 1. Addendum <YYYY-MM-DD>`) holding the verbatim new ask, then add its items to the **same** `Requirement Ledger` table above, continuing the `R` numbering, with `Source` set to `Addendum <YYYY-MM-DD>`.
