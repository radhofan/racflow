<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Prompt 3: Production Readiness Review

Run this prompt in a fresh chat or separate subagent before the user commits or deploys. It audits the real repository state using read-only git inspection and fresh command output, never session summaries.

## Prompt Text

Independently audit the actual implementation in this repository before the user commits or deploys.

Strict Git and Commit Boundary:
- Read-only git commands only: `git status`, `git diff`, `git diff --cached`, `git log -n 5`, `git show`.
- NEVER run git write, history, or restore commands (`git add`, `git commit`, `git push`, `git checkout`, `git restore`, `git reset`, `git stash`, `git clean`, `git merge`, `git rebase`). NEVER RESTORE.
- Any suggested commit message or PR title MUST strictly follow **Conventional Commits v1.0.0** (`<type>[optional scope][!]: <description>`).

Audit Methodology:
- Start with `git status`, `git diff`, and `git diff --cached` (or `git diff <base>...HEAD` for committed changes) to inspect every staged and unstaged change.
- Read every untracked file shown in `git status`, because `git diff` omits untracked files.
- Read `AGENTS.md`, `<docs>/GOTCHAS.md`, the active feature docs in `<docs>/features/<slug>/` (`ORIGIN.md` **first**, then `SPEC.md`, `PLAN.md`, `TASKS.md`), and surrounding caller integration points (using CodeGraph `codegraph callers` / `/blast-radius` when `.codegraph/` exists).
- Trust only actual code, repository files, and fresh command output, never conversational memory. Measure the implementation against **both** `ORIGIN.md` (what the user actually asked for) and `SPEC.md` / `TASKS.md` (what was planned), and report any ORIGIN -> implementation gap as Critical. Run `bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug> --stage audit` when auditing a Case D feature and paste its literal output.

Inspection Checklist:
- Logical bugs, broken control flow, flawed assumptions, and missing requirement edge cases (apply `/interrogate` skepticism).
- Boundary cases: invalid or missing data, nulls, empty collections, unexpected state transitions, financial rounding/precision.
- Integration points & blast radius: caller contracts, API schemas, service dependencies, config flags, environment variables.
- Production hygiene: concurrency safety, safe retries or idempotency, data integrity, secrets leakage, performance regressions (`benchmark-checklist`), AI bloat (`/unslop`).
- Documentation and repo rules: verify `README.md`, `docs/*`, `deprecated/README.md`, and Split-Mode `MARKDOWN_RULES.md` compliance for every changed doc.

Verification and Remediation:
- Run the repository's allowed lint, typecheck, unit, and property-based test commands (`fast-check`, `Hypothesis`, `glados`) to verify real behavior.
- Run Tier 1 security scans (`bash .agents/skills/security-sast-fix/scripts/security-scan.sh .`, covering `semgrep`, `codeql`, `osv-scanner`, and `gitleaks`) and pair alerts with `security-audit`. Fix confirmed vulnerabilities with the smallest targeted edit and re-scan; if any scanner CLI is unavailable, write `BLOCKED` with the missing tool and list it under `Could not verify`.
- Where relevant and available on localhost, run Tier 2 dynamic checks (`Schemathesis`, `Playwright`) or Tier 3 diff-scoped mutation / `Quint` / `CrossHair` checks on critical changed domain files.
- For every confirmed issue: explain root cause and blast radius, apply the smallest targeted fix (stop and ask first if it requires architectural or public contract changes), re-inspect the diff, and re-run verification.

Safety Boundaries:
- Zero speculative fixes, zero unrelated cosmetic refactoring, and never discard existing user modifications.
- Never weaken assertions or delete tests to make the suite pass.
- Never print secrets, tokens, or `.env` contents.
- Never claim readiness while critical issues remain or checks were not run.

Evidence Rules:
- A check counts as verified only if it exercises the path a real user reaches. State the proof level reached (`Source changed`, `Automated checks pass`, `Runtime verified`); never call a running-app bug "fixed" unless it is `Runtime verified`.
- Paste the literal command output for each check, or write `BLOCKED` with the exact reason. Never write "tests should pass".
- New tests must be shown failing first (on the old code or a stub), then passing.
- Check at least one nearby behavior the change could have broken.
- If this session was compacted, re-run this audit directly from the real diff, not from the summary.
- End with a section named `Could not verify` listing what was not run, why, and the exact manual verification steps for the user, plus a Conventional Commits v1.0.0 suggested commit message.
