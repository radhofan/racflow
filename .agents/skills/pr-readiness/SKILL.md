---
name: pr-readiness
description: Verify that local work is clean, validated, documented, and ready for the user to commit and open a pull request, using read-only git inspection, blast-radius checks, Tier 1 security gates, and Conventional Commits v1.0.0 messaging without running any git write commands.
disable-model-invocation: true
---

# pr-readiness

Verify that a completed change passes every readiness gate before the user commits, pushes, or opens a pull request.

## Strict Git and Conventional Commits Boundary

- Read-only git inspection only: `git status --short`, `git branch --show-current`, `git diff`, `git diff --cached`, `git log -n 5 --oneline`.
- NEVER run `git add`, `git commit`, `git push`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, or PR-creation commands unless explicitly authorized by the user for that single action.
- **Conventional Commits v1.0.0 (mandatory):** Every suggested commit message, PR title, or user-authorized commit MUST strictly follow `https://www.conventionalcommits.org/en/v1.0.0/`:
  - `<type>[optional scope][!]: <imperative lowercase description>`
  - Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`
  - Include a `BREAKING CHANGE:` footer (and `!` after type/scope) for breaking changes. Never invent custom or sloppy commit styles.

## Readiness Workflow

1. Inspect `git status --short`, `git branch --show-current`, and the complete diff (both staged and unstaged, plus all untracked files).
2. Verify every changed file belongs to the requested scope. Flag unrelated edits, AI slop (`/unslop`), debug artifacts, secrets, or generated junk.
3. Run the repository's full allowed local verification gate (lint, typecheck, tests, build, and `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .`).
4. Check documentation synchronization: confirm `README.md`, `docs/features/<slug>/{SPEC,PLAN,TASKS}.md`, `docs/ROADMAP.md`, `docs/GOTCHAS.md`, and any affected doc in `docs/` match the implementation and obey Split-Mode `MARKDOWN_RULES.md`.
5. Run an independent review (`/code-review`, `/blast-radius`, `/interrogate`, or `/production-readiness-review` in a fresh context/subagent) when the change is non-trivial.
6. Confirm required manual verification steps and visual checks are listed clearly for the user.

## Hard Gates

Do not report the change as ready while any of these remain:

- A required check failed, was skipped without explanation, or has not been re-run after the last edit.
- Actionable review or security findings remain unresolved.
- Unrelated edits, secrets, `.env` contents, or temporary debug code exist in the diff.
- Any affected document in `README.md` or `docs/` is outdated.

## Final Report

Report:

1. Current branch and changed/untracked file scope.
2. Exact checks run and their literal pass/fail evidence (or `BLOCKED`).
3. Docs updated or confirmed current.
4. Remaining blockers and manual checks under `Could not verify`.
5. **Suggested Conventional Commits v1.0.0 commit message** (and PR title/summary with before/after evidence and one-way vs. two-way door merge risk) ready for the user to commit and push.
