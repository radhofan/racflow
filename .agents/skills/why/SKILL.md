---
name: why
description: Trace the design intent, historical trade-offs, ADR context, or regression origin behind a piece of code using read-only git archaeology, ADRs, and GOTCHAS.md. Adapted from Lauren Tan (@poteto) pstack (MIT).
disable-model-invocation: true
---

# why

Answer *"why is this written like this?"*, *"when did this break?"*, or *"is it safe to remove/change this?"* using verified history instead of speculation.

## Strict Read-Only Boundary

- Allowed git commands: `git log`, `git show`, `git blame`, `git diff` (read-only only).
- NEVER run `git checkout`, `git bisect` (mutates working tree), `git restore`, or any git write command.

## Workflow

1. **Locate the symbol/lines** via CodeGraph (`codegraph_explore`) or direct file read.
2. **Check durable repo memory first**:
   - `docs/adr/` (architecture decision records)
   - `docs/GOTCHAS.md` (known traps and regressions)
   - `docs/GLOSSARY.md` (canonical domain meaning)
   - relevant `docs/features/<slug>/SPEC.md` and `PLAN.md`
3. **Run targeted read-only git archaeology**:
   - `git log -n 10 --oneline -- <path>`
   - `git log -S "<symbol>" --oneline -n 10` (when was a pattern introduced or removed?)
   - `git log -L <start>,<end>:<path> -n 5` (evolution of a specific function)
   - `git show --stat <commit>` / `git show <commit> -- <path>`
4. **Synthesize the answer cleanly**:
   - **Why it exists:** the concrete problem, constraint, or bug commit that caused this code to be written.
   - **Evidence:** commit SHA(s), ADR ID, or `GOTCHAS.md` entry.
   - **Still Load-Bearing?** Explicitly state whether the original constraint still holds today, or whether it looks obsolete and safe to revisit (and list what must be checked before removing it).
