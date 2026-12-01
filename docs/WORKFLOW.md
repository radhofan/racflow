<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# AI Coding Workflow

End-to-end engineering flow built around Lauren Tan's (`@poteto`) inverted **Trust Pyramid**, unifying Radhofan's repository conventions, Matt Pocock's AI Hero main flow, Lauren Tan's `pstack`/`how`/`brainmaxxing` discipline, Vaibhav's three-stage fresh-context review workflow with Superpowers and Ponytail constraints, Chris Titus Tech's planning templates, and a 3-tier verification stack.

## The Trust Pyramid (Push Fixes UP, Never Bloat Prose)

Every bug or repeated agent mistake should be pushed as high up the Trust Pyramid as possible — leverage is widest and cost is lowest at Level 1:

1. **Codebase** — clean module depth, API boundaries, illegal-state-preventing types (`/architect`, `/how`, `/unslop`, `codebase-design`).
2. **Static Analysis** — compilers, strict types (`tsc`, `basedpyright`, `flutter analyze`), linters, `dependency-cruiser`, SAST (`semgrep`, `codeql`), SCA (`osv-scanner`), secrets (`gitleaks`), unit tests.
3. **Verification** — property-based testing (`fast-check`, `Hypothesis` + `Pandera`, `glados`), dynamic API/UI checks (`Schemathesis`, `Playwright`, loopback `Nuclei`), opt-in lightweight formal checks (`Quint`, `CrossHair`/Z3), diff-scoped mutation testing (`StrykerJS`, `mutmut`, `mutation_test`).
4. **Prose** — `AGENTS.md`, skills, `GOTCHAS.md`, `/poteto-mode` playbooks — kept small and pruned regularly with `/meditate`.
5. **Human Review** — fresh-context `/code-review`, `/blast-radius`, `/interrogate`, `production-readiness-review`, and human sign-off.

## Lifecycle Routing

Every task starts by sizing the real diff, not how small the task feels.

| Size | Definition | Process |
|---|---|---|
| `Spike` (Case A) | feasibility check or quick investigation | run CodeGraph / `/how` / `/why` or 1 cheap probe command, report in 2 to 3 sentences |
| `Bounded` (Case B) | 1 to 3 named files, non-breaking fix or small enhancement | read `docs/GOTCHAS.md`, apply surgical fix (or `/poteto-mode`), run fresh verification, paste output |
| `Architectural` (Case C) | more than 3 files, unnamed files, new subsystem, schema or API change | run the full 7-step Idea-to-Ship main flow below with explicit approval gates |
| `Autonomous Fast-Track` (Case D) | Case C scope when you want blazing-fast single-pass delivery (`"Case D"`, `/fast-ship`, `"just build it"`, `"no back and forth"`) | silently harvest repo context to fill missing gaps, self-red-team internally, build + verify end-to-end with zero clarifying questions, and report `Assumptions Made` |

## Case D: Autonomous Fast-Track (`/fast-ship`, Zero Back-and-Forth)

Use Case D whenever you know roughly what you want on a multi-file/architectural task and want **maximum speed without grilling rounds or plan-approval pauses**:

1. **Silent Context Harvest:** the agent reads `AGENTS.md`, `README.md`, `docs/GLOSSARY.md`, `docs/GOTCHAS.md`, `docs/adr/`, and neighboring modules via CodeGraph to infer unspoken expectations, types, and styling tokens.
2. **1-Shot Internal Plan & Self-Critique:** designs clean boundaries and checks YAGNI + caller blast radius internally without stopping to ask for approval.
3. **Build & Verify End-to-End:** applies minimal surgical edits, adds behavioral/property tests, runs `/unslop`, runs all allowed verification checks + `security-scan.sh`, and syncs affected docs.
4. **Pause ONLY on One-Way Doors:** destructive DB/data drops, irreversible financial/billing side effects, paid API spend, or unapproved heavy new dependencies. Every reversible code/design decision is made autonomously.
5. **10-Second Audit Report:** closes with **`Assumptions Made`** (every gap filled in on your behalf), literal verification output, `Could not verify`, and a **Conventional Commits v1.0.0** commit message.

## Idea-to-Ship Main Flow

> [!IMPORTANT]
> **Mandatory Step-Handoff Rule:** At the end of EVERY Case C step (Steps 1–6), the agent MUST end with a `Next Step (Copy-Paste)` block naming the next step, which chat to use (`Stay in this chat` vs `Open a FRESH chat`), and one fenced ready-to-paste prompt with the real `<slug>`, `<docs>`, and ticket ID (`T1`, `T2`, ...) already filled in. If you ever forget where you are, type `/im-lost` to auto-detect the step from disk and generate the exact prompt.

### 1. Align and Shape

Start in the working directory with `/grill-with-docs` + `/architect` (or `/grill-me` outside a repo). Confirm a short kebab-case feature `<slug>` (for example `real-session-history`) and register it in `docs/ROADMAP.md` under Active Features. The agent interviews you across every branch of the design tree, updates `docs/GLOSSARY.md` with shared domain terms, keeps feature-local decisions for `docs/features/<slug>/SPEC.md`, and records only cross-cutting repo-wide trade-offs in `docs/adr/` (checking existing numbers first).

When a design choice is genuinely contested, run `/arena` to compare 2–3 competing proposals blindly. When a question needs runnable code to decide, detour with `/handoff` -> `/prototype` -> `/handoff`. When a feature is too foggy to fit in one session, start with `/wayfinder` inside `docs/features/<slug>/wayfinder/`.

### 2. Spec and Plan

Once every open question is settled, synthesize the conversation into `docs/features/<slug>/SPEC.md` (requirements, invariants, test seams, acceptance criteria) with `/to-spec` and write the concrete implementation plan in `docs/features/<slug>/PLAN.md` following `prompts/planning.md`. For high-stakes financial, auth, or sync state machines, run `formal-spec-check` (`Quint`) before coding. Stop for explicit user approval before writing any implementation code.

### 3. Critical Plan Review

Open a fresh chat or subagent (ideally on a second model) and run `prompts/critical-plan-review.md` targeting `docs/features/<slug>/SPEC.md` and `docs/features/<slug>/PLAN.md` against the actual source files and `docs/GOTCHAS.md`. The reviewer returns a verdict, severity-ranked findings grounded in real code, a YAGNI brake against speculative abstractions, and a corrected plan. Log accepted mitigations and verdict in `docs/features/<slug>/PLAN.md`.

### 4. Slice into Vertical Tickets

If the build spans multiple sessions or exceeds the smart zone (~150k tokens), run `/to-tickets` to write `docs/features/<slug>/TASKS.md` with small vertical tracer-bullet tickets (`T1`, `T2`), explicit blocking edges, and disjoint Owned Files per ticket. Keep steps 1 through 4 in one unbroken context window so grilling, spec, and ticket slicing share the exact primary reasoning.

### 5. Build with TDD, PBT, and Ponytail Discipline

Work one vertical slice at a time with `/implement` (or `/implement-spec` for parallel subagents across unblocked tickets with disjoint Owned Files, or `/poteto-mode` for goal-driven playbooks) driving `/tdd` (`test-driven-development`: red -> green -> refactor) plus `property-based-testing` (`fast-check`, `Hypothesis` + `Pandera`, `glados`) at the agreed test seams. Run `/unslop` to strip AI boilerplate before audit. Worker subagents edit only their assigned code and test files and NEVER concurrently edit shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); the parent session updates shared docs after workers finish. Follow the Ponytail ladder + Subtract Before You Add: delete/simplify -> YAGNI -> existing codebase utilities -> standard library -> native platform APIs -> installed dependencies -> minimum surgical code.

When a test or check fails, stop speculative edits immediately and switch to `diagnosing-bugs` or `systematic-debugging`: build a tight red-capable repro first, form falsifiable hypotheses, apply the smallest fix, and re-verify.

### 6. Independent Diff-Grounded Audit & Multi-Layer Verification

Before you commit or deploy, open a fresh chat or subagent and run:
- `/code-review` (two-axis Standards + Spec review)
- `/blast-radius` (CodeGraph caller & indirect consumer check) + `/interrogate` (adversarial edge-case hunt)
- `prompts/production-readiness-review.md` (`production-readiness-review` or `pr-readiness`)
- Tier 1 security scans: `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep`, `codeql`, `osv-scanner`, `gitleaks`) paired with `security-audit`
- Tier 2/3 checks where applicable: `dynamic-verify` (`Schemathesis`, `Playwright`, loopback `Nuclei`), `mutation-testing` (diff-scoped `StrykerJS` / `mutmut` / `mutation_test`), and `benchmark-checklist` for perf/ML metrics.

The reviewer uses read-only git inspection (`git status`, `git diff`, `git diff --cached`, plus reading every untracked file), pastes literal output or `BLOCKED`, ends with `Could not verify`, and drafts a **Conventional Commits v1.0.0** commit message.

### 7. Retrospective, Meditation, and Repo Memory

After a hard session or shipped feature, run `/retro` and `/meditate` before clearing the session:
- Push recurring mistakes **UP the Trust Pyramid** (turn prose traps into types, lints, or property tests, then delete the redundant prose).
- Add any remaining non-automatable trap that occurred twice to `docs/GOTCHAS.md`.
- Mark `<slug>` as `Done` in `docs/ROADMAP.md` when shipped.

## Context Hygiene and Phase Boundaries

At the end of each phase (never mid-phase), decide how to transition using Matt Pocock's phase-boundary order:

| Order | Move | When to use |
|---|---|---|
| 1 | Continue | the next phase needs this session as a primary source and enough smart-zone budget remains (~150k tokens) |
| 2 | `/clear` | everything in this session is disposable (for example between self-contained tickets) |
| 3 | `/handoff` | moving to a different agent harness, another repo or directory, a colleague, or a forked side task |
| 4 | Subagent | tightly scoped work that can run away from the keyboard, such as diff review, `/arena`, or `/how` |
| 5 | `/compact` | relevant context in the same harness when approaching the smart-zone limit; always pass focus instructions |

## Strict Repository Boundaries

- **CodeGraph first:** every project initialized or upgraded via `scripts/init-project.sh` installs `@colbymchenry/codegraph` (if missing) and initializes or syncs `.codegraph/` (`--local-only`, kept out of git). Agents reach for `codegraph_explore` (MCP) or `codegraph explore "<query>"` before `grep`/`find`.
- **Read-only git only:** (`git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git blame`, `git branch --show-current`). NEVER run git write commands on your own and NEVER run `git restore`.
- **Conventional Commits v1.0.0 (mandatory):** whenever the user explicitly instructs an agent to commit/push, or when drafting commit messages/PR titles, strictly obey `https://www.conventionalcommits.org/en/v1.0.0/`: `<type>[optional scope][!]: <description>` (`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`).
- **Coworker-safe remote mode:** use `scripts/install-remote.sh` (Zero-Touch Plugin) or `scripts/init-project.sh --stealth` (`.git/info/exclude`) when working on repos you do not own — see `docs/REMOTE_USAGE.md`.
- **Replace major UI safely:** move old files to `deprecated/` (or `src/_unused/`) first; never delete replaced UI code.
- **Doc sync:** update `README.md` and affected `docs/` files in the same task obeying Split-Mode `MARKDOWN_RULES.md`.
- **`AGENTS.md` always wins:** `AGENTS.md` overrides every skill whenever an upstream skill suggests global installs, git mutations, or non-conventional commits.
