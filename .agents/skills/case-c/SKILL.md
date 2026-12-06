---
name: case-c
description: Case C (Propose & Fix) — investigate first, post ONE in-chat proposal (root cause, files, approach, verification, scope delta), wait for a single "go", then implement and verify in the same chat. No feature folder. Use for bugs or changes whose cause or blast radius is not obvious yet, or that touch more than 3 files but do not need the full Case D feature flow.
disable-model-invocation: true
---

# case-c (Propose & Fix)

Use `/case-c` when the task needs understanding before editing: a bug with an unknown root cause, a cross-cutting config or integration mismatch, or a change that spans several files but fits in one session. It is heavier than `/case-a` (one approval gate) and much lighter than `/case-d` (no feature folder, no tickets).

Re-route to `/case-d` if the investigation shows a new subsystem, a schema migration, a breaking contract change, or more than one session of work.

## 1. Investigate (Read-Only)

- Reproduce or trace the problem on the **real surface** it occurs on. Use CodeGraph first, then targeted reads and probe commands. Follow `diagnosing-bugs` / `systematic-debugging` for bugs: build a red-capable repro, form falsifiable hypotheses.
- Do not edit implementation files during this phase.

## 2. Post ONE Proposal, Then Stop

Reply with exactly these sections and wait for the user's go-ahead:

1. **Root cause:** what is actually wrong, with file links and the evidence (literal output, log line, or code path).
2. **Fix:** the approach and the exact files to change (Ponytail ladder: delete or simplify first, minimum surgical code).
3. **Verification:** the exact commands and the proof level the fix will reach (`Automated checks pass` or `Runtime verified`). If the real surface cannot be exercised from this session, say so **now** and propose how to reach it (a script, harness, or isolated instance) instead of discovering it after the fix.
4. **Scope delta:** everything the user asked for, each marked `Fixing now` or `Not fixing (reason)`. Never drop part of the ask silently.

One proposal, one approval. Do not split it into several question rounds. If the user says "go" with changes, fold them in and proceed without re-proposing.

## 3. Fix and Verify (Same Chat)

- Implement exactly the approved proposal. Stay inside the named files; if one more file is truly required, name it in the closeout rather than stopping, unless it crosses a one-way door (`AGENTS.md` approval gates).
- Run the verification from the proposal. If a check fails, return to diagnosis; do not cascade speculative edits.
- **Proof-level vocabulary:** report `Source changed`, `Automated checks pass`, or `Runtime verified`. Never write "fixed" for a bug in a running app unless it is `Runtime verified`; otherwise write `Source fixed, running app not yet verified` plus the exact rebuild/restart step.
- **Two-strike blocker rule:** you may report a verification blocker once. If it comes up again, do not restate it; propose or build the unblock (script, harness, isolated instance) or hand the user the one exact command that removes it.

## 4. Closeout

- What changed (files), literal verification output, proof level reached, `Could not verify` with exact manual steps, scope delta outcome, and a Conventional Commits v1.0.0 message. Never run git write commands.
