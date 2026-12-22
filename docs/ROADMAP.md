<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Roadmap and Implemented Capabilities

Complete capability ledger for `racrail`, verified against repository history (`c182858` -> current `main`) and active scripts, skills, presets, and guardrails.

## Implemented Capabilities

### 1. Core Architecture, Portability, and Repo Hygiene

- [x] **Single source of truth (`AGENTS.md` + thin `CLAUDE.md`):** cross-harness rulebook readable by Claude Code, Codex, Antigravity, Gemini CLI, and Cursor (`c182858`).
- [x] **Repo-local portable skill library (84 skills, router-loaded, caveman voice on by default):** canonical `.agents/skills/` with relative symlink `.claude/skills -> ../.agents/skills` synced via `scripts/sync-skills.sh` (`c182858` -> current).
- [x] **Automated project scaffolding and safe upgrades (`scripts/init-project.sh`):** `--preset`, `--bundle all|core|none`, `--with-prompts`, `--docs-dir`, `--upgrade-defaults` (updates only managed workflow block/docs/skills while preserving project-specific rules), `--dry-run`, and `--force`.
- [x] **Deterministic repository validator (`scripts/validate.sh`):** checks required files, symlinks, all 74 `SKILL.md` frontmatters, Split-Mode `MARKDOWN_RULES.md`, XML-valid SVGs, JSON plugin manifests, bash syntax (`bash -n`), and absence of `.env` secrets.
- [x] **Deprecated UI snapshot convention:** `deprecated/` (or `src/_unused/`) archive rule so replaced screens and assets are never deleted.
- [x] **Split-Mode `MARKDOWN_RULES.md` + 30k-Star `README_GUIDE.md`:** Landing Page Mode for `README.md` with hand-drawn Excalidraw-style light/dark SVGs (`docs/assets/`), badges, alerts, and collapsible drawers; crisp structured docs for `docs/*.md`.

### 2. Idea-to-Ship Workflow, Multi-Feature Isolation, and Context Hygiene

- [x] **Lifecycle routing (`/case-a` Quick / `/case-b` Fast Ship / `/case-c` Propose & Fix / `/case-d` Architectural) + auto-reminder guardrail:** matches process weight to real diff size, guards Case D with `ORIGIN.md` + `check-traceability.sh` gate so scope is never silently dropped, enforces `Todo`->`Built`->`Verified` ticket progression, proof-level vocabulary, and the two-strike blocker rule, and keeps `/fast-ship` as an alias for `/case-b`.
- [x] **Isolated per-feature workspaces (`docs/features/<slug>/`):** immutable `ORIGIN.md` (verbatim ask + `R1..Rn` ledger), `SPEC.md` (Requirement Coverage, Existing Capability Inventory, Verification Surface), `PLAN.md`, `TASKS.md`, and `wayfinder/{MAP,ANSWERS}.md` with repo-wide `ROADMAP.md`, `GLOSSARY.md`, `GOTCHAS.md`, and `adr/`.
- [x] **Multi-subagent ownership boundaries:** disjoint Owned Files per ticket in `TASKS.md`, banning concurrent worker edits to shared docs (`72f215a`).
- [x] **Matt Pocock AI Hero full suite (39 skills):** `/grill-with-docs`, `/to-spec`, `/to-tickets`, `/implement`, `/implement-spec`, `/tdd`, `/code-review`, `/diagnosing-bugs`, `/wayfinder`, `/prototype`, `/improve-codebase-architecture`, `/setup-ts-deep-modules`, `/retro`, `/handoff`, plus smart-zone (~150k token) phase boundaries.
- [x] **Vaibhav 3-stage fresh-context review prompts + Obra Superpowers (11 skills) + Ponytail YAGNI ladder:** `prompts/planning.md`, `prompts/critical-plan-review.md`, `prompts/production-readiness-review.md`, `prompts/plan-template.html`, `verification-before-completion`, `systematic-debugging`, `test-driven-development`.
- [x] **Universal skill & workflow router (`/im-lost`):** inspects repo `AGENTS.md`, `ROADMAP.md`, and all installed `.agents/skills/` to route to the exact next chat, skill, and prompt (`eed7655`).

### 3. Lauren Tan (`@poteto`) Trust Pyramid, `pstack`, `how`, and `brainmaxxing`

- [x] **Inverted Trust Pyramid philosophy:** explicit 5-layer hierarchy (*Codebase -> Static Analysis -> Verification -> Prose -> Human Review*) pushing recurring fixes UP into types, lints, and tests instead of bloating prose.
- [x] **Goal-driven playbook router (`/poteto-mode`):** `feature`, `bug-fix`, `perf-issue`, `investigation`, and `eval` playbooks adapted to read-only git and CodeGraph.
- [x] **Codebase comprehension & archaeology (`/how`, `/why`):** CodeGraph-first subsystem walkthroughs (+ parallel `--critique` mode) and read-only git/ADR history tracing.
- [x] **Architecture, bakeoffs, and anti-slop (`/architect`, `/arena`, `/unslop`):** illegal-state-preventing types, blind cross-judged 2–3 subagent design bakeoffs, and dedicated AI boilerplate stripping.
- [x] **Adversarial verification & metrics (`/blast-radius`, `/interrogate`, `benchmark-checklist`):** CodeGraph caller impact analysis, skeptical edge-case diff hunting, and rigorous perf/ML metric vetting (*explain the number*).
- [x] **Self-pruning repo memory (`/meditate`):** `brainmaxxing`-inspired loop wired into Step 7 alongside `/retro` to promote repeated `GOTCHAS.md` traps into mechanical checks and delete stale prose.

### 4. Multi-Layer Security & 3-Tier Verification Stack (Dart, Python, TypeScript)

- [x] **Tier 1 — Local SAST, SCA, and Secret Scanning (`security-scan.sh` + `security-sast-fix`):** runs **Semgrep**, **CodeQL** (explicit bundled `*-security-extended.qls` suites in ephemeral `/tmp` DBs), **OSV-Scanner** (lockfile CVEs across Dart/Python/TS), and **Gitleaks** (redacted working-tree secrets) in one script (`bd69078`, `ad2d19e` -> current).
- [x] **Cloudflare `security-audit` skill:** 6-phase source-first threat modeling and vulnerability hunting with JSON-schema-validated ledgers (`validate-findings.cjs`, `validate-coverage-ledger.cjs`) (`bd69078`).
- [x] **Tier 2 — Property-Based Testing (`property-based-testing`):** `fast-check` (TS), `Hypothesis` + `Pandera.strategy()` (Python), and `glados` / `property_testing` (Dart/Flutter).
- [x] **Tier 2 — Dynamic Verification & Loopback DAST (`dynamic-verify`):** `Schemathesis` (FastAPI/OpenAPI/GraphQL fuzzing), `Playwright` E2E, Flutter `integration_test`, and localhost-only `Nuclei` / `OWASP ZAP` baseline checks.
- [x] **Tier 3 — Lightweight Formal Verification (`formal-spec-check`):** `Quint` (TLA+/Apalache state-machine model checking in `SPEC.md`), `CrossHair` (Python Z3 symbolic execution), `z3-solver` rule matrices, and Dart/TS exhaustive sealed/union types.
- [x] **Tier 3 — Diff-Scoped Mutation Testing (`mutation-testing`):** `StrykerJS` (TS), `mutmut` (Python), and `mutation_test` (Dart) scoped strictly to changed domain files.

### 5. Navigation, Stack Presets, UI Craft, Guardrails, and Standards

- [x] **CodeGraph-first code navigation:** auto-installs and syncs `@colbymchenry/codegraph` (`.codegraph/`, local-only) during project init/upgrade (`2acd3e7`).
- [x] **4 production-distilled stack presets (`presets/`):** `flutter-mvvm`, `nextjs-shadcn`, `python-kedro-ml` (with `basedpyright`), and `react-vite-ts`.
- [x] **Frontend craft & design intelligence:** `ui-ux-pro-max` (23 stack references) and Paul Bakaus's `impeccable` critique/polish suite (`bd69078`).
- [x] **Hard mechanical guardrails (`enforcement/`):** Claude Code deny rules, `block-git-writes.sh` PreToolUse hook, Codex rules, and optional git `pre-commit` verification hook.
- [x] **Strict Conventional Commits v1.0.0 standard:** mandatory `<type>[optional scope][!]: <description>` across `AGENTS.md`, `WORKFLOW.md`, `pr-readiness`, `pr`, and `production-readiness-review` whenever commits/pushes or PR titles are drafted or authorized.

### 6. Global Linux Package and Attach/Detach

- [x] **Zero-Touch Remote Plugin Mode (`.claude-plugin/plugin.json`, `.agents/plugin/`, `scripts/install-remote.sh`):** mount all 73 skills and rules across Antigravity (`~/.gemini/config/skills.json`), Claude Code (`claude-rw`), and Codex/Gemini/Cursor (`~/.agents/skills/`) with **0 files** inside target repos.
- [x] **Stealth Local Overlay (`scripts/init-project.sh --stealth` / `--unstealth`):** symlinks skills, writes `CLAUDE.local.md`, indexes `.codegraph/`, routes Case D docs to `~/.local/share/radhofan-workflow/workspaces/`, and hides everything in `.git/info/exclude` (0 `.gitignore` edits, 0 `git status` noise).

---

## Upcoming / Not Yet Implemented

These two major platform capabilities are planned next and are **not yet built** into `racrail`:

- [ ] **Agent Orchestration:** autonomous multi-agent task scheduling, model-to-role routing, isolated parallel execution lanes, live event streaming, and a local supervision dashboard (similar to `poteto/noodle` or Paperclip-style multi-agent orchestrators) — harmonized with Radhofan's safety and approval boundaries.
- [ ] **Software Factory:** end-to-end automated ticket-to-PR runner pipelines connecting issue trackers, unattended background build/verify loops (Tier 1–3 verification + SAST + mutation gates), continuous code-gardening bots, and run-level observability/cost telemetry (beyond the starter reference patterns in the `software-factory` skill).
