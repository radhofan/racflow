---
name: security-sast-fix
description: Run Semgrep and CodeQL static security scans against the repository, triage findings against real trust boundaries (pairing with security-audit), fix confirmed vulnerabilities with minimal surgical edits, and re-scan for literal clean proof.
---

# security-sast-fix

Use this skill whenever the user asks to run security scans, fix Semgrep or CodeQL vulnerabilities, or perform a pre-commit security gate in Step 6 (`production-readiness-review`).

## Allowed Commands

- `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .`
- `semgrep scan --config auto --severity ERROR --severity WARNING --error ...`
- `codeql database create ...` (always write temporary CodeQL databases into `/tmp/`, never inside the repository)
- `codeql database analyze ...`
- Read-only git commands only (`git status`, `git diff`). NEVER run git write or `git restore` commands.

## Scan -> Triage -> Fix -> Re-Scan Workflow

1. **Run both scanners:**
   ```bash
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh .
   ```
   Or target one tool or language explicitly:
   ```bash
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool semgrep .
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool codeql --lang javascript-typescript .
   ```
   If `semgrep` or `codeql` is not installed on the machine, report `BLOCKED` honestly with the exact missing tool and install command; never claim a clean scan that did not run.

2. **Triage every finding (pair with `security-audit`):**
   - Read the actual source file, surrounding callers, and trust boundaries for each alert.
   - Separate real exploitable vulnerabilities (injection, auth/authz bypass, SSRF, XSS, path traversal, insecure deserialization, hardcoded secrets, unsafe shell/SQL construction) from verified false positives.
   - Never add blind `# nosemgrep` or suppression comments to silence real issues. Only document a false positive when you prove with concrete code evidence why untrusted input cannot reach the sink.

3. **Apply minimal surgical fixes:**
   - Fix root causes at the trust boundary (parameterized queries, allowlist validation, safe encoding, strict auth checks, safe path resolution) following `AGENTS.md` architecture and Ponytail simplicity rules.
   - If a fix requires schema changes, public API contract breaks, or new dependencies, pause and ask the user first.
   - Add or update a regression test where a test harness exists.

4. **Re-scan and verify:**
   - Re-run `security-scan.sh` (and the repo's normal lint/typecheck/test commands).
   - Paste literal command output confirming findings are resolved (or `BLOCKED` for any unavailable scanner) and list any unverified paths under `Could not verify`.
