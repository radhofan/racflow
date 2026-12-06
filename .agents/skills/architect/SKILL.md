---
name: architect
description: Design clean module boundaries, data shapes, illegal-state-preventing types, and state machines before writing implementation code — pushing correctness up to the top of the Trust Pyramid. Adapted from Lauren Tan (@poteto) pstack (MIT).
disable-model-invocation: true
---

# architect

Use `/architect` before implementing a non-trivial subsystem (Step 1/2 of Case D, or whenever `/how --critique` reveals tangled modules). Good architecture at the top of the Trust Pyramid makes bugs impossible instead of relying on prose rules or manual code review later.

## Principles (Trust Pyramid First)

1. **Deep modules over shallow wrappers** (pairs with `codebase-design`): small, stable public interfaces hiding real complexity underneath.
2. **Make illegal states unrepresentable:**
   - **TypeScript:** discriminated unions (`type State = { kind: 'pending' } | { kind: 'paid'; txId: string }`), branded IDs, strict `tsconfig`, Zod/Drizzle schemas at boundaries.
   - **Dart / Flutter:** `sealed class` hierarchies + exhaustive `switch`, immutable models (`freezed` or `final` fields), strict null safety.
   - **Python:** Pydantic / dataclass / `TypedDict` models, `Pandera` DataFrame schemas, `Literal`/`Enum` states, `basedpyright`-clean signatures.
3. **Single source of truth:** every fact, schema, token, or business rule has exactly one owner.
4. **Explicit seams:** design where unit tests, property-based tests (`fast-check`/`Hypothesis`/`glados`), and API/E2E checks will attach before writing a line of code.

## Deliverable (Before Implementation)

Produce a concise architectural blueprint (directly into `docs/features/<slug>/SPEC.md` or `PLAN.md` when in Case D):

1. **Data Shapes & Invariants:** exact types/schemas and the invariants that must *always* hold (candidates for `fast-check`/`Hypothesis`/`glados` or `Quint` if multi-step state machine).
2. **State Machine / Lifecycle:** every valid state and allowed transition (explicitly listing invalid transitions that must be rejected).
3. **Module Boundaries & Ownership:** which folder/file owns which responsibility, respecting `AGENTS.md` architecture rules (`presets/`).
4. **Failure & Retry Semantics:** idempotency keys, transactions, timeouts, and partial-failure recovery.
5. **Test Seams:** exact public entry points where tests will prove behavior without mocking internals.
