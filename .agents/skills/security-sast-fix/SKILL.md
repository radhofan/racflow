---
name: security-sast-fix
description: Run local SAST (Semgrep + CodeQL), SCA dependency vulnerability scanning (OSV-Scanner), and secret scanning (Gitleaks) via security-scan.sh, triage findings against real trust boundaries with security-audit, fix confirmed issues surgically, and re-scan for literal clean proof.
disable-model-invocation: true
---

# security-sast-fix

Use this skill whenever running local security scans, fixing Semgrep/CodeQL/OSV-Scanner/Gitleaks findings, or performing the Step 6 pre-commit security gate (`production-readiness-review`).

## Allowed Commands

- `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (runs all 4: Semgrep + CodeQL + OSV-Scanner + Gitleaks)
- `bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool sast .` (Semgrep + CodeQL only)
- `bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool sca .` (`osv-scanner` lockfiles: `pubspec.lock`, `pyproject.toml`, `package-lock.json`, `pnpm-lock.yaml`)
- `bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool secrets .` (`gitleaks dir --redact`)
- `semgrep scan ...`, `codeql database create/analyze ...` (ephemeral DBs in `/tmp/` only), `osv-scanner scan ...`, `gitleaks dir ... --redact`
- Read-only git commands only (`git status`, `git diff`). NEVER run git write or `git restore` commands.

## Scan -> Triage -> Fix -> Re-Scan Workflow

1. **Run the full security suite:**
   ```bash
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh .
   ```
   Target a single tool or CodeQL language if needed:
   ```bash
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool semgrep .
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool codeql --lang javascript-typescript .
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool osv .
   bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool gitleaks .
   ```
   If any CLI (`semgrep`, `codeql`, `osv-scanner`, `gitleaks`) is missing, report `BLOCKED` honestly with the exact missing tool and list it under `Could not verify`. Never claim a clean scan that did not run.

2. **Triage every finding (pair with `security-audit`):**
   - Read the actual source file, surrounding callers, and trust boundaries for each SAST alert.
   - For **OSV-Scanner** CVEs, check if the vulnerable package/code path is reachable and whether a non-breaking patch upgrade resolves it (ask user before upgrading major versions or adding dependencies).
   - For **Gitleaks** alerts, NEVER print secret values — confirm whether it is a real secret (move to gitignored `.env` + placeholder in `.env.example`, warn user to rotate immediately) or a test fixture.
   - Never add blind `# nosemgrep` or inline suppression comments to silence real issues.

3. **Apply minimal surgical fixes:**
   - Fix root causes at the trust boundary (parameterized queries, allowlist validation, safe encoding, strict auth checks, safe path resolution).
   - Pause and ask the user if fixing a vulnerability requires a DB migration, public API contract break, or dependency upgrade.
   - Add or update a regression test (or property test) where a test harness exists.

4. **Re-scan and verify:**
   - Re-run `security-scan.sh` and the repo's normal lint/typecheck/test commands.
   - Paste literal output confirming findings are resolved (or `BLOCKED` for missing CLIs) and list any unverified paths under `Could not verify`.
