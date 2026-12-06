---
name: formal-spec-check
description: Apply lightweight formal verification to high-stakes state machines, financial invariants, auth/RBAC rules, and pure Python math using Quint (TLA+/Apalache model checker), CrossHair (Python Z3 symbolic execution), z3-solver, and exhaustive sealed types in Dart/TS.
disable-model-invocation: true
---

# formal-spec-check

Use lightweight formal methods selectively for **high-stakes Case D logic** where a single edge-case bug causes financial corruption, auth bypass, or deadlocks — without requiring heavyweight Lean/Coq proof engineering.

## When to Reach for Formal Verification

- Financial ledgers, double-entry accounting, multi-step approval workflows, refunds/reversals (`finance_system_mock`).
- Retry/idempotency protocols, distributed locks, offline-to-online sync state machines (`WISH`).
- Complex RBAC / permission / tax / discount rule matrices where rules might contradict or leave gaps.
- Pure Python numerical/scoring transformations where subtle edge inputs break invariants (`WISH-AI`).

## Tooling by Problem Type

### 1. State Machines & Protocols -> `Quint` (Compiles to TLA+ / Apalache)
Write a small, readable TypeScript-like `.qnt` spec during **Step 2 (`docs/features/<slug>/SPEC.md`)** before writing implementation code:

```bash
# Typecheck and run randomized + symbolic invariant checks on a Quint spec:
quint typecheck docs/features/<slug>/model.qnt
quint run docs/features/<slug>/model.qnt --invariant=noDoubleDebit --max-steps=20
quint verify docs/features/<slug>/model.qnt --invariant=noDoubleDebit
```
Use `Quint` to prove state invariants (e.g., *"balance never goes negative"*, *"approved invoice cannot transition back to draft"*, *"replayed webhook never applies twice"*) before coding.

### 2. Pure Python Symbolic Execution -> `CrossHair` (Z3 SMT Solver)
Analyzes typed Python functions with `assert` / `icontract` / `deal` pre- and post-conditions and mathematically searches for counterexample inputs:

```bash
crosshair check src/path/to/module.py
```
Ideal for pure scoring, pricing, rounding, and date/window calculations in Python.

### 3. Rule Matrices & Constraint Consistency -> `z3-solver`
Write a 30-line Python or TypeScript Z3 script in a scratch/test file to prove:
- **Completeness:** every valid input matches at least one rule.
- **Disjointness / Consistency:** no input matches two conflicting rules (e.g., two incompatible RBAC permissions or overlapping tax brackets).

### 4. Dart / TypeScript Type-Level Verification (Zero-Cost Everyday Formalism)
Push state-machine legality into the compiler itself:
- **Dart:** `sealed class` + exhaustive `switch` expressions + immutable fields (`final` / `freezed`) + strict null safety.
- **TypeScript:** discriminated unions + `never` exhaustiveness helper (`assertNever(x: never)`) + strict `tsconfig`.

## Evidence & Discipline

- Never install `quint`, `crosshair-tool`, or `z3-solver` without asking the user first; report `BLOCKED` with exact install instructions if unavailable on the machine.
- When a counterexample trace is found, fix the spec or code, re-run the checker, and paste literal clean output.
