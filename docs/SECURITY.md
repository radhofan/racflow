<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Security and Multi-Layer Verification Stack

Every repository using `radhofan-ai-coding-workflow` builds verification in **3 progressive tiers** aligned with the **Trust Pyramid** (Static Analysis -> Verification -> Human Review), pairing automated scanners with Cloudflare's `security-audit` skill so AI agents prove correctness with fresh literal output.

## Tier 1: Local Security Floor (SAST, SCA, Secrets)

Run all four Tier 1 scanners via one repo-local script without polluting the working tree (CodeQL databases live ephemerally in `/tmp`):

| Tool | Category | What it catches | Languages / Lockfiles |
|---|---|---|---|
| **Semgrep** (`semgrep/semgrep`) | SAST | fast pattern and taint rules across injection, auth flaws, unsafe shell/SQL | JS/TS, Python, Dart, Go, Java, Kotlin, Swift, Dockerfile, YAML |
| **CodeQL** (`github/codeql`) | SAST | deep interprocedural dataflow and taint analysis across callers and sinks | JS/TS, Python, Go, Java/Kotlin, C/C++, C#, Ruby, Swift |
| **OSV-Scanner** (`google/osv-scanner`) | SCA | known CVEs in third-party dependencies | `pubspec.lock`, `pyproject.toml`, `requirements.txt`, `package-lock.json`, `pnpm-lock.yaml` |
| **Gitleaks** (`gitleaks/gitleaks`) | Secrets | hardcoded API keys, tokens, and private keys in the working tree (`--redact`) | Any repository |
| **`security-audit`** (Cloudflare) | Threat Model | trust-boundary threat modeling, auth/authz review, business logic, LLM security | Any language (including Dart/Flutter) |

## Tier 2: Property-Based & Dynamic Verification

| Capability | Skill | Dart / Flutter | Python (Kedro / FastAPI) | TypeScript (Next.js / Vite) |
|---|---|---|---|---|
| **Property-Based Testing** | `property-based-testing` | `glados`, `property_testing` | `Hypothesis`, `Pandera.strategy()` | `fast-check` (Vitest / Jest) |
| **API Fuzzing / Loopback DAST** | `dynamic-verify` | API-first checks on Supabase / `WISH-AI` | `Schemathesis` (`/openapi.json`), `Nuclei` | `Schemathesis`, `Nuclei` / `OWASP ZAP` (localhost) |
| **Real User-Surface E2E** | `dynamic-verify` | `flutter test`, `integration_test` | `pytest` ASGI integration | `Playwright` |

## Tier 3: Lightweight Formal Verification & Diff-Scoped Mutation (Opt-In)

| Capability | Skill | When to use | Tools |
|---|---|---|---|
| **State-Machine Model Checking** | `formal-spec-check` | Step 2 `SPEC.md` for finance ledgers, approvals, retries, offline sync | `Quint` (compiles to TLA+ / Apalache) |
| **Symbolic Execution & SMT** | `formal-spec-check` | Pure Python math/scoring invariants, complex RBAC/tax rule matrices | `CrossHair` (Z3), `z3-solver` |
| **Diff-Scoped Mutation Testing** | `mutation-testing` | Verify new tests actually fail when changed domain logic breaks | `StrykerJS` (TS), `mutmut` (Python), `mutation_test` (Dart) |

## Installing Tier 1 Scanners Locally

```bash
# 1. Semgrep
pipx install semgrep

# 2. CodeQL CLI bundle (download latest codeql-bundle-linux64.tar.gz from github/codeql-action releases)
mkdir -p "$HOME/.local/opt"
tar -xzf codeql-bundle-linux64.tar.gz -C "$HOME/.local/opt"
export PATH="$HOME/.local/opt/codeql:$PATH"

# 3. OSV-Scanner (Google SCA)
go install github.com/google/osv-scanner/v2/cmd/osv-scanner@latest
# or download prebuilt binary from https://github.com/google/osv-scanner/releases

# 4. Gitleaks (Secrets)
# download prebuilt binary from https://github.com/gitleaks/gitleaks/releases
```

## Running Scans and Fixing Vulnerabilities

Run all four Tier 1 scanners (Semgrep + CodeQL + OSV-Scanner + Gitleaks):

```bash
bash .agents/skills/security-sast-fix/scripts/security-scan.sh .
```

Target a specific category or tool:

```bash
bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool sast .
bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool sca .
bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool secrets .
bash .agents/skills/security-sast-fix/scripts/security-scan.sh --tool codeql --lang javascript-typescript .
```

## Agent Remediation Rules

1. Run `security-scan.sh` and pair SAST/SCA/secret findings with the `security-audit` skill.
2. Verify every finding against real source code and trust boundaries before editing. Never silence a real vulnerability with `# nosemgrep` or inline suppression comments, and never print secret values.
3. Apply the smallest surgical fix at the root cause. Pause and ask the user if fixing an issue requires a database migration, public API change, or dependency upgrade.
4. Re-run `security-scan.sh` and the repo's normal checks, pasting literal output. If any scanner CLI is missing on the machine, write `BLOCKED` with the missing tool name and list it under `Could not verify`.
