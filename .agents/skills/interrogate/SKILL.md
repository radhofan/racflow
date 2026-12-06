---
name: interrogate
description: Adversarial, edge-case-focused review of a diff or implementation that hunts subtle logic flaws, race conditions, silent failures, and weak tests — complementing two-axis Standards/Spec code-review. Adapted from Lauren Tan (@poteto) pstack (MIT).
disable-model-invocation: true
---

# interrogate

Act as a skeptical staff engineer trying to **break** the current diff. Unlike `/code-review` (which checks style standards and spec compliance), `/interrogate` tries to find concrete inputs, timings, or states that make the code fail silently or corrupt data.

## Boundaries

- Read-only inspection (`git status`, `git diff`, `git diff --cached`, plus reading every untracked file and surrounding callers).
- Do NOT edit files unless the user explicitly asks to fix confirmed findings.
- Every finding MUST include a **concrete failure scenario** (exact input, sequence of calls, or state transition) — zero vague "consider handling errors" fluff.

## Interrogation Checklist

1. **Data & Boundary Attacks:**
   - Empty collections, `null`/`undefined`, zero, negative numbers, NaN/Infinity, huge strings, Unicode/timezone edge cases, duplicate keys, stale IDs.
   - Financial/numeric math: floating-point drift, rounding direction, currency/tax precision, negative totals.
2. **State & Concurrency Attacks:**
   - Double-submit, network retry / replay (is it idempotent?), out-of-order async responses, stale React/Flutter state after navigation, partial DB writes without transactions.
3. **Failure & Partial-Success Attacks:**
   - Swallowed exceptions, silent fallbacks returning empty arrays instead of errors, leaked resources, mismatched rollback state.
4. **Trust & Authorization Attacks:**
   - Missing ownership check (BOLA/IDOR), client-trusted fields, unvalidated query/path params, leaked secrets/PII in logs or error payloads.
5. **Test Honesty Check (The Oracle Problem):**
   - Are the new tests tautological or mocking away the actual logic?
   - Would mutating a key operator (`>` -> `>=`, removing an auth guard) cause a test to fail? If not, flag the exact missing assertion or property test.

## Output Format

Rank findings strictly by severity (`Critical` -> `Major` -> `Minor`). For each finding:
1. **`file:line` (`symbol`)**
2. **Concrete break scenario** (input / timing / state)
3. **Impact** (what breaks or corrupts)
4. **Smallest root-cause fix** (and what test/property/type locks it down permanently — preferring higher layers of the Trust Pyramid).

If no real issues survive interrogation, list the exact attack vectors and invariants you actually verified against the code.
