---
name: property-based-testing
description: Write and run property-based tests (PBT) to break the AI test echo chamber using fast-check (TypeScript), Hypothesis + Pandera.strategy() (Python), and glados / property_testing (Dart/Flutter). Automatically shrinks failures to minimal counterexamples.
disable-model-invocation: true
---

# property-based-testing

When an AI agent writes both code and example-based unit tests, both share the same blind spots (the **oracle problem**). Property-based testing (PBT) defines **invariants that must always hold** across hundreds/thousands of generated inputs and automatically shrinks any failure to a minimal reproducible counterexample.

## Tooling by Stack

| Stack | Primary Library | Bonus / Stateful Companion |
|---|---|---|
| **TypeScript** (`Next.js`, `Vite`, `Node`) | `fast-check` (runs inside `Vitest` or `Jest`) | `fc.commands` for stateful model testing |
| **Python** (`Kedro`, `FastAPI`, `ML`) | `hypothesis` (runs inside `pytest`) | `pandera` (`Schema.strategy()`) for DataFrames; `RuleBasedStateMachine` for stateful flows |
| **Dart / Flutter** (`WISH`, `MVVM`) | `glados` (runs inside `flutter test` / `dart test`) | `property_testing` for stateful command sequences & chaotic JSON/HTTP |

*(Always check `package.json`, `pyproject.toml`, or `pubspec.yaml` first — ask the user before installing a new test dependency.)*

## High-Value Invariant Patterns (Pick the Right Property)

1. **Round-trip / Serialization:** `decode(encode(x)) == x` (JSON, DTOs, ARB/URL encoding, Drizzle/Supabase mappers).
2. **Conservation / Accounting Laws (Finance):** `sum(debits) == sum(credits)`, `balance_after == balance_before + delta`, no negative totals, integer/cent precision never drifts across splits.
3. **Idempotency:** `f(f(x)) == f(x)` (retries, deduplicated webhooks, normalization, formatting, upsert operations).
4. **Bounds & Shape Invariants (ML / Scoring):** scores always stay in `[0.0, 1.0]` (never `NaN`/`Inf`), output length matches input length, Pandera DataFrame schema holds across empty/single-row/extreme-float DataFrames.
5. **Oracle / Differential Equivalence:** `fast_impl(x) == simple_reference_impl(x)` (optimized query, new cache, refactored algorithm).
6. **Stateful Model-Checking:** random sequences of API/repository actions (`add`, `edit`, `delete`, `retry`) against an in-memory reference model — ensures no impossible state is ever reached.

## Stack Templates

### TypeScript (`fast-check` + Vitest)
```ts
import { describe, it, expect } from "vitest";
import fc from "fast-check";

describe("ledger allocation invariants", () => {
  it("preserves total cents across any split", () => {
    fc.assert(
      fc.property(
        fc.integer({ min: 0, max: 1_000_000_00 }),
        fc.integer({ min: 1, max: 24 }),
        (totalCents, parts) => {
          const shares = splitCents(totalCents, parts);
          expect(shares).toHaveLength(parts);
          expect(shares.reduce((a, b) => a + b, 0)).toBe(totalCents);
          expect(Math.max(...shares) - Math.min(...shares)).toBeLessThanOrEqual(1);
        }
      )
    );
  });
});
```

### Python (`Hypothesis` + `Pandera`)
```python
from hypothesis import given, strategies as st
import pandera as pa

@given(scores=st.lists(st.floats(min_value=-1e6, max_value=1e6, allow_nan=False, allow_infinity=False), min_size=1))
def test_normalized_scores_stay_bounded(scores):
    out = normalize_scores(scores)
    assert len(out) == len(scores)
    assert all(0.0 <= v <= 1.0 for v in out)

# With Pandera schemas in WISH-AI:
@given(df=InputSchema.strategy(size=5))
def test_pipeline_preserves_output_contract(df):
    result = transform_features(df)
    OutputSchema.validate(result)
```

### Dart / Flutter (`glados`)
```dart
import 'package:glados/glados.dart';

void main() {
  Glados<List<int>>().test('sorting is idempotent and preserves length', (items) {
    final once = sortWardrobeIds(items);
    final twice = sortWardrobeIds(once);
    expect(once.length, items.length);
    expect(twice, equals(once));
  });
}
```

## Counterexample Workflow

1. Write the property test against the **public seam** (never private internals).
2. Run the test suite. When PBT finds a failing counterexample, record the exact **seed + shrunk input** from terminal output.
3. Fix the root cause (never weaken the property or filter away valid edge inputs unless the spec genuinely excludes them).
4. Promote any truly nasty shrunk counterexample into an explicit named regression example alongside the property test.
5. Paste literal test output proving the suite passes.
