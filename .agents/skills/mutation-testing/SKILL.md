---
name: mutation-testing
description: Run diff-scoped mutation testing (StrykerJS for TypeScript, mutmut for Python, mutation_test for Dart) on changed domain files to verify that tests actually fail when code logic is mutated — catching weak or tautological AI-written tests.
disable-model-invocation: true
---

# mutation-testing

Code coverage only proves code was *executed*, not that tests actually *assert* correct behavior. Mutation testing intentionally injects small faults (`>` -> `>=`, `+` -> `-`, deleting early returns or auth guards) and checks whether your test suite **kills** each mutant.

## Golden Rule: Always Diff-Scope!

Full-repo mutation testing is too slow for interactive workflows. Always scope mutation testing strictly to **domain/logic files changed in the current diff** (via read-only `git diff --name-only`). Never mutate generated code, migrations, UI snapshots, or boilerplate.

## Commands by Stack

### 1. TypeScript (`StrykerJS` with Vitest / Jest)
```bash
# Mutate only the specific changed domain files:
npx stryker run --mutate "src/domain/ledger.ts,src/domain/auth.ts"
```

### 2. Python (`mutmut`)
```bash
# Target only changed module(s) and their fast unit test file(s):
mutmut run --paths-to-mutate src/wish_ai/common/scoring.py --tests-dir tests/
mutmut results
```

### 3. Dart / Flutter (`mutation_test`)
```bash
# Run against targeted domain files using an XML mutation ruleset:
dart run mutation_test lib/domain/scoring.dart
```

## Interpreting Surviving Mutants

1. **Inspect every surviving mutant** (the exact line and operator change that did NOT break any test).
2. Classify each survivor:
   - **Real test gap:** add a focused behavioral or property-based test (`fast-check` / `Hypothesis` / `glados`) that kills the mutant without coupling to private internals.
   - **Equivalent mutant:** a mutation that produces identical observable behavior (e.g., logging string tweak) — document briefly and skip.
   - **Dead / redundant code:** if mutating a condition changes nothing observable, run `/unslop` — the code itself may be dead!
3. Never install `stryker`, `mutmut`, or `mutation_test` without user approval; report `BLOCKED` and list under `Could not verify` if unavailable.
4. Paste literal mutation score (killed / total) and surviving-mutant triage before claiming completion.
