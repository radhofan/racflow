---
name: case-d
description: Case D (Architectural) — the feature-scoped Idea-to-Ship flow (Step 0 Capture through Step 7 Close) for new subsystems, more than 3 files, unnamed files, schema/API/breaking changes. Captures the original request verbatim in ORIGIN.md, forbids silent scope cuts, enforces a traceability gate script at every handoff, plans runtime verification up front, and always moves tickets forward (Todo -> Built -> Verified). Formerly "Case C".
disable-model-invocation: true
---

# case-d (Architectural: Idea-to-Ship, Never Drop Scope)

Use `/case-d` for architectural work: a new subsystem, more than 3 files, unnamed files, a schema migration, or a breaking contract change, where the user wants interactive alignment and approval gates. Prompts that say **"Case C Step N"** were written before the rename and mean **Case D Step N**.

Each feature lives in an external XDG workspace created by `racflow workspace init <slug>` (`~/.local/state/racflow/workspaces/<repo-id>/features/<slug>/`, leaving **0 files** in the target repo), or `<docs>/features/<slug>/` if the repo already tracks `docs/features/`. Copy templates from `_template/` (handled automatically by `racflow workspace init <slug>`).

## Non-Negotiable Rules

1. **The original request is the target, not the spec.** `ORIGIN.md` holds the user's request verbatim plus the `R1..Rn` ledger. Every step is measured against it.
2. **No silent scope cuts.** An agent never narrows, defers, or drops an `R` or an existing capability on its own. It shows a **Scope Delta** and waits for explicit approval, recorded as `Approved: <date> "<user quote>"`.
3. **The gate is the judge.** Run the traceability gate at the end of Steps 2, 3b, 4, every Step 5 ticket, and Step 6. A step **cannot hand off while the gate fails**:

   ```bash
   racflow check <slug>               # auto: spec or tasks (resolves external workspace or docs/features/)
   racflow check <slug> --stage audit # Step 6
   # Fallback without CLI: bash .agents/skills/case-d/scripts/check-traceability.sh <feature-dir>
   ```

   Paste its literal output in the step's reply.
4. **Verification is planned, not discovered.** Every acceptance criterion has a `Verification Surface` row in `SPEC.md` (command or harness). A missing runtime harness becomes ticket `T0` at slicing, never a blocker found during the last ticket.
5. **Tickets always move forward.** Statuses are `Todo` -> `Built` -> `Verified`, or `Blocked (unblock: Tn)`. Handoffs name the next workable ticket, never "re-verify the previous ticket in a fresh chat".
6. **Proof-level vocabulary.** Say `Source changed`, `Automated checks pass`, or `Runtime verified`. "Fixed" or "done" is only allowed at the ticket's `Required Proof` level.
7. **Two-strike blocker rule.** A verification blocker may be reported once. On the second encounter, open or build the unblock ticket (or give the single exact command that removes it). Never restate the same blocker across chats.

## Steps

| Step | Chat | Do | Writes | Gate |
|---|---|---|---|---|
| 0. Capture | Chat 1 | Paste the request and every proposal it references **verbatim**; extract every promised item as `R1..Rn` (one per bullet, proposal-table row, "and also", and expected-to-keep capability). Confirm the ledger with the user in one message. | `ORIGIN.md`, `ROADMAP.md` entry | ledger non-empty |
| 1. Align | Chat 1 | `/grill-with-docs` + `/architect` (`/wayfinder`, `/arena`, `/prototype` as needed). End with a **Scope Delta**: every `R` the alignment wants to narrow, defer, or drop, plus every existing capability that would not carry over. Get explicit approval per item. | `GLOSSARY.md`, `adr/` (cross-cutting only) | - |
| 2. Spec & Plan | Chat 1 | `/to-spec` + `prompts/planning.md`. `SPEC.md` must fill `Requirement Coverage`, `Existing Capability Inventory`, and `Verification Surface`. Stop for approval. | `SPEC.md`, `PLAN.md` | `check-traceability.sh` (spec) |
| 3a. Red-Team | FRESH chat | `prompts/critical-plan-review.md`: reads `ORIGIN.md` first, reports ORIGIN -> SPEC drift, then plan risks against real code. | findings | - |
| 3b. Merge | Chat 1 | Apply accepted findings, log verdict + drift result in `PLAN.md`. | `SPEC.md`, `PLAN.md` | `check-traceability.sh` (spec) |
| 4. Slice | Chat 1 | `/to-tickets` into `TASKS.md`: `T0` harness first if any surface says `No (T0)`; every `In Scope` `R` in a ticket's `Covers`; Owned Files disjoint; Shared Touchpoints declared; `Required Proof` per ticket. | `TASKS.md` | `check-traceability.sh` (tasks) |
| 5. Build | FRESH chat per ticket | `/implement` / `/tdd` (+ `property-based-testing`, `/unslop`) inside the ticket's Owned Files + Shared Touchpoints. Set status `Built` when automated checks pass, `Verified` only with literal proof at the required level under `- Proof:`. | code, `TASKS.md` status | `check-traceability.sh` (tasks) |
| 6. Audit | FRESH chat | `/code-review` (Spec axis reads `ORIGIN.md` + `SPEC.md`), `/blast-radius`, `/interrogate`, `security-scan.sh`, `prompts/production-readiness-review.md`. | audit report | `check-traceability.sh --stage audit` |
| 7. Close | Build chat | `/retro` + `/meditate`; mark `<slug>` `Done` in `ROADMAP.md`; open follow-up slugs for every approved `Deferred` `R`. | `GOTCHAS.md`, `ROADMAP.md` | - |

## Step 5 Ticket Loop (No Verification Ping-Pong)

1. Pick the **frontier**: the lowest ticket that is `Todo` or `Built` with all `Blocked By` tickets at `Built` or better (a `Built` blocker only gates tickets that truly need its runtime behavior).
2. Build it. When automated checks pass, set `Built`.
3. Run its exit checks at `Required Proof`. If they pass, paste the literal output into `- Proof:` and set `Verified`.
4. If runtime proof is impossible from this session, set `Blocked (unblock: Tn)`, where `Tn` is the existing harness ticket or a new one you add to `TASKS.md` right now. Then move to the next frontier ticket. Do not loop back to it until `Tn` is `Verified`.
5. Worker subagents never edit `TASKS.md`; the parent session updates statuses after workers finish.
6. "The running app" is a real surface: a source change that has not been rebuilt and exercised is `Source changed`, not fixed.

## Mandatory Step Handoff

End every step (0 through 6) with:

```text
Gate: <literal last line of check-traceability.sh, or "n/a" for Steps 0, 1, 3a>
Progress: <V> verified / <B> built / <T> todo / <K> blocked (of <N> tickets); requirements <in-scope>/<total> in scope, <deferred> deferred (approved)
```

followed by a **`Next Step (Copy-Paste)`** section: the exact next step (`Step 5 of 7: Build T3`), **Stay in this chat** or **Open a FRESH chat**, and one fenced `text` prompt with the real `<slug>`, `<docs>`, and ticket ID filled in (templates in `.agents/skills/im-lost/SKILL.md`). The next step always advances the frontier.
