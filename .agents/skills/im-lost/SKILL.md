---
name: im-lost
description: Universal workflow router and Case D step detector when you are lost, forgot what step comes next, or want the exact copy-paste prompt to proceed. Inspects AGENTS.md, ROADMAP.md, docs/features/<slug>/ (ORIGIN, SPEC, PLAN, TASKS), the traceability gate, git status, and all installed skills — then outputs a ready-to-paste fenced prompt with real <slug>, <docs>, and ticket ID already filled in.
disable-model-invocation: true
---

# I'm Lost (Universal Workflow Router & Next-Step Prompt Generator)

Use `/im-lost` whenever you forget what step comes next, forget which chat to use, forget which skill fits, or want the **exact copy-paste prompt** to keep moving without reading docs.

**Read-only mode:** Never edit application code or run git write commands during `/im-lost`. Your ONLY job is to inspect the repo's real state and hand the user a **1-click copy-paste prompt** with zero unfilled placeholders.

## Step 1: Inspect Real Repo State First

Before answering, inspect:

1. `AGENTS.md` — detect `<docs>` path (`docs` vs `docs/docs` in Kedro repos) and project rules.
2. `<docs>/ROADMAP.md` and `<docs>/features/` — find active `<slug>` folders (if several exist, use timestamps and `ROADMAP.md` status to pick the most recent active `<slug>` and list the others in 1 line).
3. Inside `<docs>/features/<slug>/`, check which artifacts exist and their real state:
   - Does `ORIGIN.md` exist with a non-empty `Requirement Ledger`?
   - Does `SPEC.md` exist? Does it have `Requirement Coverage`, `Existing Capability Inventory`, and `Verification Surface`?
   - Does `PLAN.md` record a Critical Plan Review verdict and an ORIGIN -> SPEC drift result?
   - Does `TASKS.md` exist? Read the `Ticket Graph` and find the **frontier ticket**: the lowest `Todo`/`Built` ticket whose blockers are `Built` or better, skipping `Blocked (unblock: Tn)` tickets until `Tn` is `Verified`.
4. Run `bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug>` (read-only) and note PASS or the first failures.
5. Run read-only `git status --short` to see whether implementation files are modified (Step 5 underway or Step 6 due).
6. Scan installed `.agents/skills/*/SKILL.md` frontmatter when a non-Case-D or project-specific skill fits better.

## Step 2: Auto-Detect the Exact Case & Step

| Case | Command | Name | When it applies |
|---|---|---|---|
| **Case A** | `/case-a` | `Quick` | Question, probe, or isolated non-breaking fix in **1 to 3 named files**. |
| **Case B** | `/case-b` (`/fast-ship`) | `Fast Ship` | Case D scope when the user wants **zero back-and-forth**, one autonomous pass. |
| **Case C** | `/case-c` | `Propose & Fix` | Root cause or blast radius unclear; investigate, **one** proposal, one "go", fix in the same chat. |
| **Case D** | `/case-d` | `Architectural` | New subsystem, **>3 files**, unnamed files, schema/API/breaking change (Step 0 to 7 flow). |

> [!NOTE]
> Legacy names: old "Case A/B" = new **Case A**; old "Case D / `/fast-ship`" = new **Case B**; old "Case C Step N" = new **Case D Step N**. Map legacy prompts silently and answer with the new names.

### Case D Auto-Detection Rules (From Files on Disk)

| Observed State in `<docs>/features/<slug>/` + gate + `git status` | You Just Finished | **Exact Next Step** | **Which Chat** |
|---|---|---|---|
| No `<slug>` folder, or no `ORIGIN.md` (or only `wayfinder/`) | Nothing / Fog | **Step 0: Capture** | Chat 1 (Planning) |
| `ORIGIN.md` exists, alignment not done or no `SPEC.md` | Step 0 (Capture) | **Step 1: Align** (ends with Scope Delta) | Stay in Chat 1 |
| Aligned in chat, missing `SPEC.md` or `PLAN.md` | Step 1 (Align) | **Step 2: Spec & Plan** | Stay in Chat 1 |
| `SPEC.md` + `PLAN.md` exist, gate FAILS | Step 2 (incomplete) | **Fix Step 2** (coverage, inventory, or surface gaps listed by the gate) | Stay in Chat 1 |
| `SPEC.md` + `PLAN.md` exist, gate PASSES, no review verdict | Step 2 (Spec & Plan) | **Step 3a: Red-Team Plan** | **Open a FRESH chat** |
| `PLAN.md` has review findings not yet merged | Step 3a (Red-Team output) | **Step 3b: Merge Review Fixes** | Back in Chat 1 |
| Verdict logged, gate PASSES, multi-session, no `TASKS.md` | Step 3 (Red-Team) | **Step 4: Slice Tickets** | Stay in Chat 1 |
| `TASKS.md` exists, frontier ticket `T<N>` exists | Step 4 or previous ticket | **Step 5: Build `T<N>`** | **Open a FRESH chat** |
| All non-blocked tickets `Verified`, some `Blocked (unblock: Tn)` with `Tn` not done | Step 5 (partial) | **Step 5: Build `Tn`** (the unblock ticket) | **Open a FRESH chat** |
| Every ticket `Verified` (or approved single-session plan built) | Step 5 (Build) | **Step 6: Audit** | **Open a FRESH chat** |
| Audit passed and user ready to ship | Step 6 (Audit) | **Step 7: Close Loop** | Build chat (before `/clear`) |

Never route back to "re-verify a `Built` ticket in a fresh chat" when a frontier ticket exists; `Built` tickets get verified when their harness ticket lands or during their own build chat.

## Step 3: Copy-Paste Prompt Templates (ALWAYS Pre-Fill Real Values!)

**CRITICAL RULE:** NEVER leave `<slug>`, `<docs>`, or `<T#>` as raw placeholders when you know the real values from Step 1. Substitute the actual `<slug>` (e.g. `missions-kanban`), actual `<docs>` (`docs` or `docs/docs`), and actual ticket ID directly into the fenced `text` block.

### 1. Step 0 — Capture (Chat 1)

```text
/case-d Step 0 — Feature slug: <slug>. Create <docs>/features/<slug>/ORIGIN.md from <docs>/features/_template/ORIGIN.md. Paste my original request and every proposal it references VERBATIM, then extract every promised item (each bullet, each proposal-table row, each existing capability I expect to keep) into the Requirement Ledger as R1..Rn. Register <slug> in <docs>/ROADMAP.md. Show me the ledger to confirm. Do not edit implementation code. End with the copy-paste prompt for Step 1.
```

### 2. Step 1 — Align (Stay in Chat 1)

```text
/grill-with-docs — Feature slug: <slug>. Align on <docs>/features/<slug>/ORIGIN.md. Use /architect to shape clean boundaries and illegal-state-preventing types. Update <docs>/GLOSSARY.md and record only cross-cutting decisions in <docs>/adr/. End with a Scope Delta listing every R or existing capability you propose to narrow, defer, or drop, and wait for my explicit approval of each. Do not edit implementation code. End with the copy-paste prompt for Step 2.
```

### 3. Step 2 — Spec & Plan (Stay in Chat 1)

```text
/to-spec — Feature slug: <slug>. Write <docs>/features/<slug>/SPEC.md from <docs>/features/_template/SPEC.md: fill Requirement Coverage for every R in ORIGIN.md (cuts only with my recorded approval), Existing Capability Inventory, and Verification Surface for every acceptance criterion. Write <docs>/features/<slug>/PLAN.md following <docs>/prompts/planning.md. Run bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug> and paste its output; do not hand off while it fails. Stop for my approval. Do not touch implementation files. End with the copy-paste prompt for Step 3 (fresh chat).
```

### 4. Step 3a — Red-Team Plan (Open a FRESH Chat)

```text
Read <docs>/prompts/critical-plan-review.md and follow it strictly to red-team <docs>/features/<slug>/ORIGIN.md, SPEC.md, and PLAN.md against the real codebase and <docs>/GOTCHAS.md. Report ORIGIN -> SPEC drift first. Do not write implementation code. End with the copy-paste prompt to merge accepted findings back into Chat 1.
```

### 5. Step 3b — Merge Review Findings (Back in Chat 1)

```text
Incorporate the accepted Critical and Major findings and any ORIGIN -> SPEC drift fixes into <docs>/features/<slug>/SPEC.md and PLAN.md, log the verdict and drift result in PLAN.md, run bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug>, paste its output, and confirm readiness for Step 4 (or Step 5 if single-session). End with the copy-paste prompt for the next step.
```

### 6. Step 4 — Slice into Vertical Tickets (Stay in Chat 1)

```text
/to-tickets — Feature slug: <slug>. Write <docs>/features/<slug>/TASKS.md from <docs>/features/_template/TASKS.md: T0 verification harness first if any Verification Surface row says No (T0); every In Scope R in some ticket's Covers; disjoint Owned Files; Shared Touchpoints declared; Required Proof per ticket. Run bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug> and paste its output. End with the copy-paste prompt to build the first ticket in a fresh chat.
```

### 7. Step 5 — Build Frontier Ticket (Open a FRESH Chat per ticket)

```text
/implement — Case D Step 5, ticket <T#> only, from <docs>/features/<slug>/TASKS.md, following ORIGIN.md, SPEC.md, PLAN.md, and AGENTS.md. Use /tdd (plus property-based-testing for critical invariants), run /unslop, stay inside <T#>'s Owned Files and Shared Touchpoints, add no unapproved dependencies. Set <T#> to Built when automated checks pass and to Verified only with literal proof at its Required Proof level; if runtime proof is impossible here, set Blocked (unblock: Tn) and add Tn. Run the traceability gate, print the Progress line, and end with the copy-paste prompt for the next frontier ticket (or Step 6 if every ticket is Verified).
```

*(If single-session with no `TASKS.md`, replace `ticket <T#> only, from <docs>/features/<slug>/TASKS.md` with `implement <docs>/features/<slug>/PLAN.md`.)*

### 8. Step 6 — Fresh Pre-Commit Audit (Open a FRESH Chat)

```text
/code-review — Run a full pre-commit audit using /blast-radius, /interrogate, and <docs>/prompts/production-readiness-review.md against <docs>/features/<slug>/ORIGIN.md, SPEC.md, TASKS.md, AGENTS.md, <docs>/GOTCHAS.md, and MARKDOWN_RULES.md. Run bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug> --stage audit and bash .agents/skills/security-sast-fix/scripts/security-scan.sh . (paired with security-audit), fix confirmed vulnerabilities, use read-only git commands only, paste literal check output, end with Could not verify, provide a Conventional Commits v1.0.0 commit message, and end with the copy-paste prompt for Step 7.
```

### 9. Step 7 — Close Loop & Prune Memory (Build Chat, before `/clear`)

```text
/retro and /meditate — Review what slowed us down or failed repeatedly during <slug>. Push recurring traps UP the Trust Pyramid into types, lints, or tests, prune stale prose from <docs>/GOTCHAS.md, open follow-up slugs in <docs>/ROADMAP.md for every approved Deferred requirement, and mark <slug> as Done.
```

### 10. Other Cases

```text
/case-b — Fast Ship (no back and forth) for <slug or goal>. Build my Requirement Ledger first, read <docs>/features/<slug>/ (if present), AGENTS.md, README.md, <docs>/GLOSSARY.md, <docs>/GOTCHAS.md, and CodeGraph neighbors to fill gaps without asking. Implement end-to-end, run /unslop and all allowed checks, paste literal output, report every R as Done (proof level) or Not done (reason), list Assumptions Made, and give a Conventional Commits v1.0.0 message.
```

```text
/case-c — Propose & Fix: <problem>. Investigate read-only on the real surface, then post ONE proposal (root cause with evidence, files, fix, verification and proof level, scope delta) and wait for my go. Then implement and verify in this chat.
```

## Step 4: Mandatory Output Format (Short, Actionable, Zero Fluff)

Always reply in these exact 4 tight parts:

1. **Where you are:** Case (`A`, `B`, `C`, or `D`), active `<slug>`, existing artifacts, gate result, and the Progress line (e.g. `ORIGIN + SPEC + PLAN, gate PASS, no review verdict -> Step 3a of 7`).
2. **Which chat to use:** **Stay in this chat** OR **Open a FRESH chat** (bolded clearly).
3. **Copy-paste next prompt:** one fenced `text` block with real `<slug>`, `<docs>`, and `<T#>` ALREADY FILLED IN.
4. **Optional shortcut (1 line):** only if helpful (e.g. *"Want zero back-and-forth instead? Paste the `/case-b` prompt"*).
