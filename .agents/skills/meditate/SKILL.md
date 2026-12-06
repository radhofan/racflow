---
name: meditate
description: Audit and prune repo memory (GOTCHAS.md, AGENTS.md, skills) by promoting repeated prose rules UP the Trust Pyramid into deterministic types, linters, tests, or scripts — and deleting stale or redundant prose. Adapted from Lauren Tan (@poteto) poteto/brainmaxxing (MIT).
disable-model-invocation: true
---

# meditate

Inspired by Lauren Tan's `poteto/brainmaxxing` (`reflect` -> `ruminate` -> `meditate`) and the **Poteto Trust Pyramid**: prose rules in `AGENTS.md` and `GOTCHAS.md` are the *most fragile* layer of trust (agents forget them as files grow). Periodically run `/meditate` in Step 7 (alongside `/retro`) to **shrink prose and strengthen mechanical enforcement**.

## When to Run

- After shipping a Case D feature or after a tough debugging session (`/retro`).
- Whenever `docs/GOTCHAS.md` exceeds ~20 entries or `AGENTS.md` starts feeling bloated.
- When agents keep ignoring a rule that is already written in Markdown.

## 4-Step Meditation Loop

### 1. Audit Current Prose Memory
Read:
- `AGENTS.md` (project-specific rules section)
- `docs/GOTCHAS.md`
- recent `docs/adr/` and active `docs/features/*/SPEC.md`

### 2. Classify Every Entry Against the Trust Pyramid
For each rule or gotcha, assign one action:

| Action | Meaning | Example |
|---|---|---|
| **Promote to Codebase (Level 1)** | Fix the underlying API, folder layout, or module boundary so the mistake is impossible | Replace loose string status with a `sealed class` / TS discriminated union |
| **Promote to Static Analysis (Level 2)** | Turn the prose rule into a compiler/linter/dependency-cruiser/Semgrep rule | Replace *"never import `lib/` directly"* with a `dependency-cruiser` error rule |
| **Promote to Verification (Level 3)** | Lock the invariant into a unit test, property test (`fast-check`/`Hypothesis`/`glados`), or `Schemathesis` check | Replace *"remember debits must equal credits"* with a `fast-check` invariant test |
| **Keep & Sharpen in Prose (Level 4)** | Truly non-automatable domain judgment or external constraint — tighten to 1 crisp line | *"Never promote MLflow `@champion` without user approval"* |
| **Prune / Delete** | Obsolete, already enforced by tooling, duplicated, or referencing deleted files | Remove gotchas for retired screens or fixed dependencies |

### 3. Propose the Concrete Promotion Plan
Present a compact table of:
- **Promotions** (which prose bullet becomes which lint/type/test rule)
- **Deletions / Consolidations** (exact lines to remove or merge)
- **Net line reduction** in `AGENTS.md` / `docs/GOTCHAS.md`

### 4. Apply Approved Edits & Verify
Once the user approves (or for safe doc-only pruning when asked), apply the changes, run the repo's verification checks to prove promoted rules actually bite, and paste literal output.
