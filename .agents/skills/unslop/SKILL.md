---
name: unslop
description: Strip AI-generated slop from a diff or target files — removing speculative wrappers, redundant comments, defensive dead code, duplicate helpers, and bloated prose while preserving behavior and verifying all checks still pass. Adapted from Lauren Tan (@poteto) pstack (MIT).
disable-model-invocation: true
---

# unslop

AI coding agents leave behind predictable bloat ("slop"). Run `/unslop` on your current diff or target files before final audit to apply the **Subtract Before You Add** principle cleanly.

## What Counts as Slop

1. **Narrating comments:** comments that restate the next line (`// increment counter`, `// check if user exists`, `// return result`). Keep only comments that explain *non-obvious why*, invariants, or external constraints.
2. **Speculative abstractions:** single-use helper wrappers, premature factories, unused config flags, pass-through classes, or "just in case" interfaces with one implementation.
3. **Redundant defensive checks:** repeated null/type checks inside private helpers for invariants already guaranteed by the type system or caller boundary.
4. **Duplicate utilities:** hand-rolled helpers that already exist in the codebase, standard library, or installed dependencies (violates the Ponytail ladder).
5. **Diff clutter:** unrelated formatting churn, dead imports, leftover debug logs, or verbose AI-sounding prose ("seamlessly", "robust", "comprehensive", "leverage") in docs and error messages.

## Process

1. **Inspect scope first** using read-only git (`git status`, `git diff`, `git diff --cached`) or the named target files. Stay strictly within the user's change scope — never refactor unrelated files.
2. **List concrete deletions/simplifications** with file + line references before editing.
3. **Preserve intentional documentation:** never delete public API docstrings, safety invariants, or existing unrelated comments.
4. **Apply minimal subtractive edits** — prefer deleting code over rewriting it.
5. **Re-verify:** run the repo's allowed lint, typecheck, and test commands and paste literal output proving behavior is unchanged.
