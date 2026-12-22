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

Every task starts by sizing the real diff and speed preference, not how small the task feels.

| Case | Command | Definition | Process |
|---|---|---|---|
| A: `Quick` | `/case-a` | question, probe, or non-breaking fix in 1 to 3 named files | CodeGraph / `/how` / `/why` answer in 2 to 3 sentences, or read `GOTCHAS.md`, apply a surgical fix, run fresh verification, paste output |
| B: `Fast Ship` | `/case-b` (alias `/fast-ship`) | Case D scope when you want zero back-and-forth | Requirement Ledger first, silent context harvest, internal self-red-team, build + verify end-to-end, report every requirement as `Done (proof level)` / `Not done (reason)` plus `Assumptions Made` |
| C: `Propose & Fix` | `/case-c` | root cause or blast radius unclear, fits one session | read-only investigation on the real surface, ONE proposal (root cause, files, fix, verification, scope delta), one "go", fix + verify in the same chat |
| D: `Architectural` | `/case-d` | new subsystem, more than 3 files, unnamed files, schema or API change | full Step 0 to 7 Idea-to-Ship flow below with `ORIGIN.md`, the traceability gate, and explicit approval gates |

Legacy names: old Case A and B are now Case A; old Case D (`/fast-ship`) is now Case B; old Case C is now Case D.

## Case B: Fast Ship (`/case-b`, Zero Back-and-Forth)

Use Case B whenever you know roughly what you want on a multi-file or architectural task and want **maximum speed without grilling rounds or plan-approval pauses**:

1. **Requirement Ledger:** the agent lists every ask as `R1..Rn` before touching code, so speed never silently narrows scope.
2. **Silent Context Harvest:** reads `AGENTS.md`, `README.md`, `docs/GLOSSARY.md`, `docs/GOTCHAS.md`, `docs/adr/`, and neighboring modules via CodeGraph to infer unspoken expectations, types, and styling tokens.
3. **1-Shot Internal Plan & Self-Critique:** designs clean boundaries and checks YAGNI, caller blast radius, and capability carry-over internally without stopping for approval.
4. **Build & Verify End-to-End:** minimal surgical edits, behavioral/property tests, `/unslop`, all allowed checks + `security-scan.sh`, doc sync. Two-strike blocker rule applies.
5. **Pause ONLY on One-Way Doors:** destructive DB/data drops, irreversible financial/billing side effects, paid API spend, or unapproved heavy new dependencies.
6. **10-Second Audit Report:** the Requirement Ledger with proof levels, **`Assumptions Made`**, literal verification output, `Could not verify`, and a **Conventional Commits v1.0.0** commit message.

## Case C: Propose & Fix (`/case-c`)

1. **Investigate read-only** on the real surface (CodeGraph, repro, `diagnosing-bugs`).
2. **Post ONE proposal and stop:** root cause with evidence, files, fix, verification with the proof level it will reach (and how to reach the real surface if it is not reachable from the session), and a scope delta marking every ask `Fixing now` or `Not fixing (reason)`.
3. **Fix and verify in the same chat** after one "go". Report `Source changed`, `Automated checks pass`, or `Runtime verified`; never "fixed" for an untested running app.

## Idea-to-Ship Main Flow (Case D)

> [!IMPORTANT]
> **Never drop scope, always move forward.** The original request lives verbatim in `docs/features/<slug>/ORIGIN.md` as ledger rows `R1..Rn`. No agent narrows, defers, or drops a requirement or an existing capability without the user's recorded approval. `bash .agents/skills/case-d/scripts/check-traceability.sh docs/features/<slug>` runs at the end of Steps 2, 3b, 4, each Step 5 ticket, and Step 6 (`--stage audit`), and a step NEVER hands off while it fails. Every step ends with the gate result, a `Progress` line, and a `Next Step (Copy-Paste)` block naming the next frontier ticket. Type `/im-lost` to auto-detect the step from disk.

### 0. Capture the Origin

Write `docs/features/<slug>/ORIGIN.md` from the template: paste the user's request and every proposal it references **verbatim**, then extract every promised item (each bullet, each proposal-table row, each existing capability the user expects to keep) as `R1..Rn`. The file is append-only; later asks go into dated addenda with new `R` IDs. Register `<slug>` in `docs/ROADMAP.md`.

### 1. Align and Shape

Start in the working directory with `/grill-with-docs` + `/architect` (or `/grill-me` outside a repo), aligning on `ORIGIN.md`. The agent interviews you across every branch of the design tree, updates `docs/GLOSSARY.md` with shared domain terms, keeps feature-local decisions for `docs/features/<slug>/SPEC.md`, and records only cross-cutting repo-wide trade-offs in `docs/adr/` (checking existing numbers first). Alignment ends with a **Scope Delta**: every `R` or existing capability the agent proposes to narrow, defer, or drop, each approved explicitly by the user.

When a design choice is genuinely contested, run `/arena` to compare 2–3 competing proposals blindly. When a question needs runnable code to decide, detour with `/handoff` -> `/prototype` -> `/handoff`. When a feature is too foggy to fit in one session, start with `/wayfinder` inside `docs/features/<slug>/wayfinder/`.

### 2. Spec and Plan

Once every open question is settled, synthesize the conversation into `docs/features/<slug>/SPEC.md` (requirements, invariants, test seams, acceptance criteria) with `/to-spec`, including three gated sections: `Requirement Coverage` (every `R` In Scope, or Deferred/Dropped with `Approved: <date> "<quote>"`), `Existing Capability Inventory` (everything a replaced subsystem does today: Carried Over or approved Deprecated), and `Verification Surface` (a command or harness per acceptance criterion; a missing runtime harness becomes ticket `T0`). Then write the concrete implementation plan in `docs/features/<slug>/PLAN.md` following `prompts/planning.md`. For high-stakes financial, auth, or sync state machines, run `formal-spec-check` (`Quint`) before coding. Run the traceability gate, paste its output, and stop for explicit user approval before writing any implementation code.

### 3. Critical Plan Review

Open a fresh chat or subagent (ideally on a second model) and run `prompts/critical-plan-review.md` targeting `docs/features/<slug>/ORIGIN.md`, `SPEC.md`, and `PLAN.md` against the actual source files and `docs/GOTCHAS.md`. The reviewer first reports ORIGIN -> SPEC drift (any requirement or capability lost without approval), then returns a verdict, severity-ranked findings grounded in real code, a YAGNI brake against speculative abstractions, and a corrected plan. Log accepted mitigations, the drift result, and the verdict in `docs/features/<slug>/PLAN.md`, then re-run the gate.

### 4. Slice into Vertical Tickets

If the build spans multiple sessions or exceeds the smart zone (~150k tokens), run `/to-tickets` to write `docs/features/<slug>/TASKS.md` with small vertical tracer-bullet tickets (`T0` verification harness first when the spec needs one, then `T1`, `T2`), explicit blocking edges, disjoint Owned Files, declared Shared Touchpoints (registries, `lib.rs`, `mod.rs`), the `R` IDs each ticket covers, and a `Required Proof` level (`automated` or `runtime`). Every In Scope `R` must be covered; the gate enforces it. Keep steps 1 through 4 in one unbroken context window so grilling, spec, and ticket slicing share the exact primary reasoning.

### 5. Build with TDD, PBT, and Ponytail Discipline

Work one vertical slice at a time with `/implement` (or `/implement-spec` for parallel subagents across unblocked tickets with disjoint Owned Files, or `/poteto-mode` for goal-driven playbooks) driving `/tdd` (`test-driven-development`: red -> green -> refactor) plus `property-based-testing` (`fast-check`, `Hypothesis` + `Pandera`, `glados`) at the agreed test seams. Run `/unslop` to strip AI boilerplate before audit. Worker subagents edit only their assigned code and test files and NEVER concurrently edit shared docs (`TASKS.md`, `ROADMAP.md`, `README.md`, `GLOSSARY.md`, `GOTCHAS.md`); the parent session updates shared docs after workers finish. Follow the Ponytail ladder + Subtract Before You Add: delete/simplify -> YAGNI -> existing codebase utilities -> standard library -> native platform APIs -> installed dependencies -> minimum surgical code.

Ticket status moves `Todo` -> `Built` (automated checks green) -> `Verified` (literal proof at the required level under `- Proof:`), or `Blocked (unblock: Tn)` with a real unblock ticket, after which the build moves on to the next frontier ticket instead of looping. Report proof levels (`Source changed`, `Automated checks pass`, `Runtime verified`); an unrebuilt running app is never "fixed". A verification blocker may be reported once; the second time, the agent builds or opens the unblock ticket.

When a test or check fails, stop speculative edits immediately and switch to `diagnosing-bugs` or `systematic-debugging`: build a tight red-capable repro first, form falsifiable hypotheses, apply the smallest fix, and re-verify.

### 6. Independent Diff-Grounded Audit & Multi-Layer Verification

Before you commit or deploy, open a fresh chat or subagent and run:
- `check-traceability.sh docs/features/<slug> --stage audit` (every ticket `Verified`, nothing dropped since `ORIGIN.md`)
- `/code-review` (two-axis Standards + Spec review; the Spec axis reads `ORIGIN.md` and `SPEC.md`)
- `/blast-radius` (CodeGraph caller & indirect consumer check) + `/interrogate` (adversarial edge-case hunt)
- `prompts/production-readiness-review.md` (`production-readiness-review` or `pr-readiness`)
- Tier 1 security scans: `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep`, `codeql`, `osv-scanner`, `gitleaks`) paired with `security-audit`
- Tier 2/3 checks where applicable: `dynamic-verify` (`Schemathesis`, `Playwright`, loopback `Nuclei`), `mutation-testing` (diff-scoped `StrykerJS` / `mutmut` / `mutation_test`), and `benchmark-checklist` for perf/ML metrics.

The reviewer uses read-only git inspection (`git status`, `git diff`, `git diff --cached`, plus reading every untracked file), pastes literal output or `BLOCKED`, ends with `Could not verify`, and drafts a **Conventional Commits v1.0.0** commit message.

### 7. Retrospective, Meditation, and Repo Memory

After a hard session or shipped feature, run `/retro` and `/meditate` before clearing the session:
- Push recurring mistakes **UP the Trust Pyramid** (turn prose traps into types, lints, or property tests, then delete the redundant prose).
- Add any remaining non-automatable trap that occurred twice to `docs/GOTCHAS.md`.
- Open follow-up slugs in `docs/ROADMAP.md` for every approved `Deferred` requirement.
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

- **CodeGraph first:** `racrail attach` (or `racrail index`) installs `@colbymchenry/codegraph` (if missing) and initializes or syncs `.codegraph/` (`--local-only`, hidden in `.git/info/exclude`). Agents reach for `codegraph_explore` (MCP) or `codegraph explore "<query>"` before `grep`/`find`.
- **Read-only git only:** (`git status`, `git diff`, `git diff --cached`, `git log`, `git show`, `git blame`, `git branch --show-current`). NEVER run git write commands on your own and NEVER run `git restore`.
- **Conventional Commits v1.0.0 (mandatory):** whenever the user explicitly instructs an agent to commit/push, or when drafting commit messages/PR titles, strictly obey `https://www.conventionalcommits.org/en/v1.0.0/`: `<type>[optional scope][!]: <description>` (`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`).
- **Global install & attach/detach:** install `racrail` once globally on Linux and run `racrail attach` / `racrail detach` per repo (hidden in `.git/info/exclude`, 0 git status noise) — see `docs/TUTORIAL.md` and `docs/REMOTE_USAGE.md`.
- **Replace major UI safely:** move old files to `deprecated/` (or `src/_unused/`) first; never delete replaced UI code.
- **Doc sync:** update `README.md` and affected `docs/` files in the same task obeying Split-Mode `MARKDOWN_RULES.md`.
- **`AGENTS.md` always wins:** `AGENTS.md` overrides every skill whenever an upstream skill suggests global installs, git mutations, or non-conventional commits.
