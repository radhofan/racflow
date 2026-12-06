---
name: how
description: Deep architectural explanation of how a subsystem, feature, or code path actually works — with an optional parallel Critique Mode that surfaces design flaws. Adapted from Lauren Tan (@poteto) poteto/how and pstack (MIT).
disable-model-invocation: true
---

# how

Explain how a real subsystem, feature, or execution path works from primary source code — like a senior staff engineer walking a teammate through the real system, never guessing from filenames or docs alone.

## Boundaries

- **Read-only.** Never edit source files or run git write commands during `/how`.
- **CodeGraph first.** When `.codegraph/` exists, start with `codegraph_explore` (MCP) or `codegraph explore "<symbol or subsystem>"` to pull verbatim definitions and call paths before reading raw files.
- **Cite exact paths and symbols.** Every factual claim must point to a real file path and symbol name you actually read.

## Modes

### 1. Explain Mode (Default)

Use when the user asks *"how does X work?"* or needs to understand an unfamiliar subsystem:

1. **Locate entry points and boundaries** via CodeGraph (`codegraph_explore` / `codegraph callers`) or targeted reads.
2. **Decompose complex subsystems** into parallel read-only exploration angles (e.g., data flow, state lifecycle, error handling, external boundaries) using subagents when a subsystem spans many modules.
3. **Trace end-to-end execution** from trigger/input -> validation/routing -> core logic -> persistence/side effects -> response/UI state.
4. **Deliver a crisp onboarding brief**:
   - **One-paragraph mental model** (what owns what, and why).
   - **Execution flow** (compact numbered call path with `file:symbol` references).
   - **Key invariants & state ownership** (what must stay true and where truth lives).
   - **Gotchas / sharp edges** (referencing `docs/GOTCHAS.md` and `docs/adr/` if present).

### 2. Critique Mode (`/how --critique` or "how does X work and what's wrong with it?")

1. Run **Explain Mode** first so the critique is anchored in verified reality.
2. Spawn 1–2 fresh read-only review perspectives to surface real structural flaws:
   - leaky abstractions / shallow wrappers
   - duplicated sources of truth or race conditions
   - missing boundary validation or untestable seams
   - places where constraints live in prose instead of types/linters/tests (Trust Pyramid violations)
3. Rank findings by real impact and suggest the smallest structural improvement (pointing to `/architect` or `/improve-codebase-architecture` if refactoring is warranted).
