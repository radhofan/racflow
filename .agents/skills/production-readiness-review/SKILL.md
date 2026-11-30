---
name: production-readiness-review
description: Run a diff-grounded production readiness audit in a fresh context or subagent before the user commits or deploys. Inspects read-only git status and diffs, verifies real runtime behavior with literal output, checks nearby regressions, and ends with a Could not verify list.
---

# production-readiness-review

Run this skill in a fresh context or separate subagent whenever auditing completed work before the user commits or deploys.

## Strict Git Boundary

- Read-only git commands only: `git status`, `git diff`, `git diff --cached`, `git log -n 5`.
- NEVER run git write or destructive commands: `git add`, `git commit`, `git push`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`.
- The user handles all git operations.

## Audit Steps

1. Inspect repository state with `git status`, `git diff`, and `git diff --cached` (or `git diff <base>...HEAD` if changes are already committed).
2. Read every untracked file shown in `git status`, because `git diff` does not include untracked files.
3. Read `docs/GOTCHAS.md` (if present) and surrounding caller/integration code.
4. Trust only actual repository files and fresh command output, never session memory or summaries. Use the approved plan or `docs/SPEC.md` only as the requirements checklist.
5. Check for:
   - Logical bugs, broken control flow, invalid/null/empty boundary cases, and unexpected state transitions.
   - Integration breaks: caller contracts, API schemas, configuration flags, and environment variables.
   - Production hygiene: safe retries/idempotency, data integrity, secrets leakage, performance regressions, and outdated docs (`README.md`, `docs/*`).
   - Scope discipline: zero unrelated reformatting, zero weakened test assertions, zero unrequested features.
6. Run the repository's allowed verification commands (lint, typecheck, tests) and security SAST scans (`bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` for `semgrep` + `codeql`, pairing findings with `security-audit`). Fix confirmed vulnerabilities with minimal targeted edits and re-scan; write `BLOCKED` if a scanner CLI is not installed.
7. Check at least one nearby behavior the change could have broken.
8. If this session was compacted, re-run the audit directly from the real diff rather than the summary.

## Remediation Rule

- For confirmed issues, explain root cause and blast radius, apply the smallest targeted fix, re-inspect the diff, and re-run verification.
- If a fix requires architectural changes or alters public contracts, stop and ask the user first.

## Evidence Rules

- Paste the literal command output for each check, or write `BLOCKED` with the exact reason. Never write "tests should pass".
- New tests must be shown failing first (on the old code or a stub), then passing.
- A check counts as verified only if it exercises the path a real user reaches.
- End every audit with a section titled `Could not verify` listing what was not run and why, plus exact manual verification steps for the user.
