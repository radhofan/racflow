---
name: blast-radius
description: Analyze the full downstream impact and hidden breakage risk outside the immediate diff using CodeGraph callers, shared state tracing, and contract checks before shipping. Adapted from Lauren Tan (@poteto) pstack (MIT).
disable-model-invocation: true
---

# blast-radius

Tests and diff reviews often focus only on the lines that changed. `/blast-radius` maps **everything outside the diff** that could silently break.

## Read-Only Boundary

- Read-only git (`git status`, `git diff`, `git diff --cached`) + CodeGraph inspection only. Never run git write commands or `git restore`.

## Process

1. **Extract every modified surface** from `git diff` and `git diff --cached` (and untracked files from `git status`):
   - changed function signatures, return types, exceptions, or nullability
   - changed DB schemas, migrations, serialization formats, or env vars
   - changed API routes, status codes, headers, or event payloads
   - changed shared UI tokens, state stores, or CSS/theme variables
2. **Trace callers and consumers with CodeGraph first**:
   - Run `codegraph_explore` / `codegraph callers <symbol>` for every changed exported symbol.
   - Check cross-repo or cross-layer consumers (e.g., Flutter app consuming `WISH-AI` FastAPI endpoints, Next.js pages consuming Drizzle schema, Edge Functions).
3. **Inspect hidden coupling**:
   - Shared mutable state, caches, cookies/JWT claims, queues, or retry/idempotency keys.
   - Implicit assumptions (ordering, timezone/currency precision, default values, feature flags).
   - Build flavors / deployment configs (`dev` vs `prod`, Dockerfiles, CI workflows).
4. **Classify merge danger and prove safety**:
   - **Door type:** `Two-way` (easily reversible) vs `One-way` (migration, public API break, irreversible data/state mutation).
   - **Blast radius rating:** `Local` (single module) | `Subsystem` (multiple callers) | `Cross-System` (API/DB/mobile/auth boundary).
   - **Unverified consumers:** list every caller or adjacent flow that was NOT exercised by tests under `Could not verify`, and recommend at least one concrete nearby regression check to run.
