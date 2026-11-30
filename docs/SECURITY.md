<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Security Scanning and Remediation (Semgrep and CodeQL)

Every repository using `radhofan-ai-coding-workflow` pairs static analysis (`semgrep` and `codeql`) with Cloudflare's `security-audit` skill so AI coding agents can scan, triage, fix confirmed vulnerabilities, and prove the fix with fresh scan output.

## Tools and Coverage

| Tool | What it catches<img width="330" height="0"> | Languages |
|---|---|---|
| Semgrep (`semgrep/semgrep`) | fast pattern and taint rules across security bugs, auth flaws, injection, and secrets | JS/TS, Python, Dart, Go, Java, Kotlin, Swift, Dockerfile, YAML |
| CodeQL (`github/codeql`) | deep interprocedural dataflow and taint analysis across callers and sinks | JS/TS, Python, Go, Java/Kotlin, C/C++, C#, Ruby, Swift |
| `security-audit` (Cloudflare) | trust-boundary threat modeling, auth/authz review, business logic, and LLM security | Any language (including Dart/Flutter) |

## Installing Semgrep and CodeQL Locally

Install Semgrep once on your machine:

```bash
pipx install semgrep
```

Install the CodeQL CLI bundle once on your machine (download the latest `codeql-bundle-linux64.tar.gz` from `https://github.com/github/codeql-action/releases`, unpack it, and add `codeql` to `PATH`):

```bash
mkdir -p "$HOME/.local/opt"
tar -xzf codeql-bundle-linux64.tar.gz -C "$HOME/.local/opt"
export PATH="$HOME/.local/opt/codeql:$PATH"
codeql --version
```

## Running Scans and Fixing Vulnerabilities

From any repository upgraded with this workflow, run both scanners without polluting the working tree (CodeQL databases are built in `/tmp`):

```bash
bash .agents/skills/security-sast-fix/scripts/security-scan.sh .
```

Run only one scanner or override the CodeQL language:

```bash
bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool semgrep .
bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool codeql --lang javascript-typescript .
```

## Agent Remediation Rules

1. Run `security-scan.sh` (or `semgrep` and `codeql` directly) and pair findings with the `security-audit` skill.
2. Verify every finding against real source code and trust boundaries before editing. Never silence a real vulnerability with `# nosemgrep` or inline suppression comments.
3. Apply the smallest surgical fix at the root cause. Pause and ask the user if fixing a vulnerability requires a database migration, public API change, or new dependency.
4. Re-run `security-scan.sh` and the repo's normal checks, pasting literal output. If `semgrep` or `codeql` is not installed on the current machine, write `BLOCKED` with the missing tool name and list it under `Could not verify`.
