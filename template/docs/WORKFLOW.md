<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Daily Workflow Playbook

Quick reference for working with AI agents in this repository. Built around the inverted **Trust Pyramid** (*Codebase -> Static Analysis -> Verification -> Prose -> Human Review*): push recurring fixes UP the pyramid into types, lints, and tests instead of bloating prose. Every Case D (`Architectural`) feature lives in its own isolated folder (`docs/features/<slug>/`, or `docs/docs/features/<slug>/` in Kedro repos) so multiple features and subagents never collide.

## Pick Your Flow by Task Size

| Case | Command | When to use | What you do |
|---|---|---|---|
| Case A: `Quick` | `/case-a` | question, probe, or isolated non-breaking fix in 1 to 3 named files | ask normally; agent answers in 2 to 3 sentences (CodeGraph / `/how` / `/why`), or reads `GOTCHAS.md`, applies a surgical edit, runs checks, and pastes real output |
| Case B: `Fast Ship` | `/case-b` (alias `/fast-ship`) | Case D scope when you want zero back-and-forth | agent builds a Requirement Ledger first, harvests context silently, self-red-teams, builds + verifies end-to-end without pausing, and reports every requirement + `Assumptions Made` |
| Case C: `Propose & Fix` | `/case-c` | root cause or blast radius unclear, fits one session | agent investigates read-only, posts ONE proposal (root cause, files, fix, verification, scope delta), waits for one "go", then implements and verifies in the same chat |
| Case D: `Architectural` | `/case-d` | new subsystem, >3 files, unnamed files, schema, API, or breaking change | pick a `<slug>` and follow Step 0 to 7 below; `ORIGIN.md` + traceability gate prevent silent scope cuts |

Legacy names: old Case A/B = new Case A; old Case D (`/fast-ship`) = new Case B; old Case C = new Case D.

## Ready-to-Paste Case B & Case C Prompts

### 1. Case B: Fast Ship (Zero Back-and-Forth)

```text
/case-b — Fast Ship (no back and forth). Describe the outcome you want. Build a Requirement Ledger of every ask first. Fill missing context from AGENTS.md, README.md, GLOSSARY.md, GOTCHAS.md, adr/, and CodeGraph neighbors. Do not stop to ask clarifying questions or plan approval unless hitting an irreversible destructive/financial/dependency one-way door. Build cleanly, run /unslop and all allowed verification checks, paste literal output, mark every requirement Done (proof level) or Not done (reason), list Assumptions Made, and give a Conventional Commits v1.0.0 message.
```

### 2. Case C: Propose & Fix (One Proposal, Same Chat)

```text
/case-c — Propose & Fix: <describe the bug or change>. Investigate read-only on the real surface first, then post ONE proposal (root cause with evidence, files, fix, verification and proof level, scope delta) and wait for my go. Then implement and verify in this chat.
```

## Case D: Feature-Scoped Flow (Step 0 to 7)

> [!IMPORTANT]
> **Never drop scope, always move forward.** Every Case D feature captures the user's request verbatim in `features/<slug>/ORIGIN.md` as `R1..Rn`. No agent narrows, defers, or drops a requirement or existing capability without explicit recorded approval. `bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug>` runs at Steps 2, 3b, 4, every Step 5 ticket, and Step 6 (`--stage audit`) — handoff is blocked while it fails. Every step closes with the gate result, a `Progress` line, and a `Next Step (Copy-Paste)` block naming the next frontier ticket. Type `/im-lost` anytime to auto-detect your step from disk.

| Step | Chat | Command or Prompt | Artifact Written |
|---|---|---|---|
| 0. Capture | Chat 1 (Planning) | `/case-d Step 0` | `features/<slug>/ORIGIN.md` (verbatim ask + `R1..Rn` ledger), registers `<slug>` in `ROADMAP.md` |
| 1. Align | Chat 1 (same chat) | `/grill-with-docs` + `/architect` (or `/wayfinder`, `/arena`) | updates `GLOSSARY.md`, cross-cutting `adr/`, ends with user-approved Scope Delta |
| 2. Spec and Plan | Chat 1 (same chat) | `/to-spec` + `prompts/planning.md` (+ `formal-spec-check` for critical state machines) | `SPEC.md` (Coverage, Capability Inventory, Verification Surface) + `PLAN.md`; passes traceability gate, stops for approval |
| 3. Red-Team Plan | Chat 2 (Fresh chat) | `prompts/critical-plan-review.md` | checks ORIGIN -> SPEC drift first, then audits `PLAN.md` against real code and `GOTCHAS.md` |
| 4. Slice | Chat 1 (Planning) | `/to-tickets` (multi-session) | `TASKS.md` (`T0` harness if needed, `Covers` R#, disjoint Owned Files, Shared Touchpoints, Required Proof); passes gate |
| 5. Build | Chat 3 (Fresh per ticket) | `/implement` or `/tdd` + `property-based-testing`, then `/unslop` | builds one frontier ticket (`Todo` -> `Built` -> `Verified`, or `Blocked (unblock: Tn)`) with proof at required level |
| 6. Audit | Chat 4 (Fresh chat) | `/code-review` + `/blast-radius` + `/interrogate` + `prompts/production-readiness-review.md` | audits against `ORIGIN.md` + `SPEC.md`, gate `--stage audit`, Tier 1–3 checks, literal output, `Could not verify`, Conventional Commit |
| 7. Close Loop | Build chat (before clear) | `/retro` + `/meditate` | promotes repeat traps UP the Trust Pyramid, opens follow-up slugs for approved Deferred R#, marks `<slug>` `Done` |

## Ready-to-Paste Case D Prompts

Replace `<slug>` with your short kebab-case feature name (for example `real-session-history`) and `<docs>` with `docs` (or `docs/docs` in Kedro repos).

### 1. Step 0: Capture (Chat 1)

```text
/case-d Step 0 — Feature slug: <slug>. Create <docs>/features/<slug>/ORIGIN.md from <docs>/features/_template/ORIGIN.md. Paste my original request and every proposal it references VERBATIM, then extract every promised item (each bullet, each proposal-table row, each existing capability I expect to keep) into the Requirement Ledger as R1..Rn. Register <slug> in <docs>/ROADMAP.md. Show me the ledger to confirm. Do not edit implementation code.
```

### 2. Step 1: Align (Chat 1, same chat)

```text
/grill-with-docs — Feature slug: <slug>. Align on <docs>/features/<slug>/ORIGIN.md. Use /architect to shape clean boundaries and illegal-state-preventing types. Update <docs>/GLOSSARY.md and record only cross-cutting decisions in <docs>/adr/. End with a Scope Delta listing every R or existing capability you propose to narrow, defer, or drop, and wait for my explicit approval of each. Do not edit implementation code.
```

### 3. Step 2: Spec and Plan (Chat 1, same chat)

```text
/to-spec — Feature slug: <slug>. Write <docs>/features/<slug>/SPEC.md from <docs>/features/_template/SPEC.md: fill Requirement Coverage for every R in ORIGIN.md (cuts only with my recorded approval), Existing Capability Inventory, and Verification Surface for every acceptance criterion. Write <docs>/features/<slug>/PLAN.md following <docs>/prompts/planning.md. Run bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug> and paste its output; do not hand off while it fails. Stop for my approval. Do not touch implementation files.
```

### 4. Step 3: Red-Team Plan (Chat 2, fresh chat)

```text
Read <docs>/prompts/critical-plan-review.md and follow it strictly to red-team <docs>/features/<slug>/ORIGIN.md, SPEC.md, and PLAN.md against the real codebase and <docs>/GOTCHAS.md. Report ORIGIN -> SPEC drift first. Do not write implementation code.
```

After reviewing findings, paste the accepted Critical and Major fixes back into Chat 1: incorporate these findings into `<docs>/features/<slug>/SPEC.md` and `PLAN.md`, log the verdict and drift result in `PLAN.md`, run `check-traceability.sh`, and confirm readiness to slice.

### 5. Step 4: Slice (Chat 1, multi-session)

```text
/to-tickets — Feature slug: <slug>. Write <docs>/features/<slug>/TASKS.md from <docs>/features/_template/TASKS.md: T0 verification harness first if any Verification Surface row says No (T0); every In Scope R in some ticket's Covers; disjoint Owned Files; Shared Touchpoints declared; Required Proof per ticket. Run bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug> and paste its output.
```

### 6. Step 5: Build (Chat 3, fresh chat per ticket)

```text
/implement — Case D Step 5, ticket T1 only, from <docs>/features/<slug>/TASKS.md following ORIGIN.md, SPEC.md, PLAN.md, and AGENTS.md. Use /tdd + property-based-testing for critical invariants, run /unslop, stay inside T1's Owned Files and Shared Touchpoints, add no unapproved dependencies. Set Built when automated checks pass and Verified only with literal proof at Required Proof (or Blocked (unblock: Tn) and add Tn). Run check-traceability.sh, print Progress, and give the copy-paste prompt for the next frontier ticket.
```

### 7. Step 6: Audit (Chat 4, fresh chat before you commit)

```text
/code-review — Run a full pre-commit audit using /blast-radius, /interrogate, and <docs>/prompts/production-readiness-review.md against <docs>/features/<slug>/ORIGIN.md, SPEC.md, TASKS.md, AGENTS.md, <docs>/GOTCHAS.md, and MARKDOWN_RULES.md. Run bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug> --stage audit and bash .agents/skills/security-sast-fix/scripts/security-scan.sh . (paired with security-audit), fix confirmed vulnerabilities, use read-only git commands only, paste literal check output, end with Could not verify, and provide a Conventional Commits v1.0.0 commit message.
```

### 8. Step 7: Close the Loop (before clearing build chat)

```text
/retro + /meditate — Review what slowed us down or failed repeatedly in this session. Push recurring traps UP the Trust Pyramid into types, lints, or tests, prune stale prose from <docs>/GOTCHAS.md, open follow-up slugs in <docs>/ROADMAP.md for every approved Deferred requirement, and mark <slug> as Done.
```

## Conventional Commits v1.0.0 (Mandatory)

Whenever you explicitly instruct an AI agent to commit or push — or whenever it drafts a commit message or PR title — it MUST follow `https://www.conventionalcommits.org/en/v1.0.0/`:

```text
<type>[optional scope][!]: <imperative lowercase description>

[optional body explaining why]

[optional footer(s), e.g. BREAKING CHANGE: ...]
```

Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.

## Command Cheat Sheet

| Situation | Command to type |
|---|---|
| Quick question, probe, or 1–3 file surgical fix | `/case-a` |
| Blazing-fast multi-file build with zero back-and-forth | `/case-b` (alias `/fast-ship`) |
| Unclear bug/change needing one proposal then same-chat fix | `/case-c` |
| Full architectural feature (Step 0 to 7, never drop scope) | `/case-d` (`/grill-with-docs` -> `/to-spec` -> `/to-tickets`) |
| Lost or unsure what to do / which skill exists | `/im-lost` (universal router) or `/poteto-mode` (goal-driven playbooks) |
| Check Case D requirement traceability gate | `bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug>` |
| Locate symbols or call paths before grep/find | `codegraph_explore` MCP or `codegraph explore "<query>"` |
| Understand a subsystem or trace git/ADR history | `/how` (or `/how --critique`) and `/why` |
| Design boundaries or bakeoff 2–3 architectures | `/architect` and `/arena` |
| Build a ticket or behavior test-first | `/implement` or `/tdd` + `property-based-testing` |
| Strip AI boilerplate / redundant comments | `/unslop` |
| Stubborn bug or perf/ML metric regression | `/diagnosing-bugs`, `systematic-debugging`, `benchmark-checklist` |
| Pre-commit audit & hidden caller impact | `/code-review`, `/blast-radius`, `/interrogate`, `production-readiness-review` |
| Tier 1 security scan (SAST + SCA + Secrets) | `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` + `security-audit` |
| Tier 2/3 verification (API fuzz, E2E, Formal, Mutation) | `dynamic-verify`, `formal-spec-check`, `mutation-testing` |
| Frontend UI design, polish, or critique | `ui-ux-pro-max` and `impeccable` |
| Write or review `README.md` | read `README_GUIDE.md` + `markdown-rules` |
| Prune bloated `GOTCHAS.md` & push fixes UP the pyramid | `/retro` and `/meditate` |
| Switch harness or move to a fresh directory | `/handoff` |
