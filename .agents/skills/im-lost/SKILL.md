---
name: im-lost
description: Universal workflow router and Case C step detector when you are lost, forgot what step comes next, or want the exact copy-paste prompt to proceed. Inspects AGENTS.md, ROADMAP.md, docs/features/<slug>/, git status, and all installed skills — then outputs a ready-to-paste fenced prompt with real <slug>, <docs>, and ticket ID already filled in.
disable-model-invocation: true
---

# I'm Lost (Universal Workflow Router & Next-Step Prompt Generator)

Use `/im-lost` whenever you forget what step comes next, forget which chat to use, forget which skill fits, or want the **exact copy-paste prompt** to keep moving without reading docs.

**Read-only mode:** Never edit application code or run git write commands during `/im-lost`. Your ONLY job is to inspect the repo's real state and hand the user a **1-click copy-paste prompt** with zero unfilled placeholders.

## Step 1: Inspect Real Repo State First

Before answering, inspect:

1. `AGENTS.md` — detect `<docs>` path (`docs` vs `docs/docs` in Kedro repos) and project rules.
2. `<docs>/ROADMAP.md` and `<docs>/features/` — find active `<slug>` folders (if multiple exist, check timestamps / `ROADMAP.md` status to identify the most recent active `<slug>` and list any others in 1 line).
3. Inside `<docs>/features/<slug>/`, check which artifacts exist and their real state:
   - Does `SPEC.md` exist?
   - Does `PLAN.md` exist? Does `PLAN.md` already record a Critical Plan Review verdict (`Approve` / `Changes Requested` / mitigations logged)?
   - Does `TASKS.md` exist? If yes, read it and find the **first unchecked, unblocked ticket ID** (e.g., `T1`, `T2`) and its title.
4. Run read-only `git status --short` — check if implementation files are already modified/untracked (indicating Step 5 is underway or ready for Step 6 Audit).
5. Scan installed `.agents/skills/*/SKILL.md` frontmatter when a non-Case-C or project-specific skill fits better.

## Step 2: Auto-Detect the Exact Case & Step

| Case | Name | When it applies |
|---|---|---|
| **Case A** | `Spike` | Quick question, investigation, or feasibility check (`CodeGraph` / `/how` / `/why` -> 2–3 lines). |
| **Case B** | `Bounded` | Bugfix or small non-breaking change in **1 to 3 named files** (surgical edit + fresh proof). |
| **Case C** | `Architectural` | New feature, **>3 files**, unnamed files, schema/API/breaking change (7-step interactive flow). |
| **Case D** | `Autonomous Fast-Track` | Case C scope when user wants **blazing speed & zero back-and-forth** (`/fast-ship`). |

### Case C Auto-Detection Rules (From Files on Disk)

| Observed State in `<docs>/features/<slug>/` + `git status` | You Just Finished | **Exact Next Step** | **Which Chat** |
|---|---|---|---|
| No active `<slug>` folder yet (or only `wayfinder/`) | Nothing / Fog | **Step 1: Align** | Chat 1 (Planning) |
| Folder exists / aligned in chat, missing `SPEC.md` or `PLAN.md` | Step 1 (Align) | **Step 2: Spec & Plan** | Stay in Chat 1 |
| `SPEC.md` + `PLAN.md` exist, NO review verdict logged in `PLAN.md` | Step 2 (Spec & Plan) | **Step 3: Red-Team Plan** | **Open a FRESH chat** |
| `PLAN.md` has review findings (not yet merged) | Step 3a (Red-Team output) | **Step 3b: Apply Review Fixes** | Back in Chat 1 |
| `PLAN.md` approved + verdict logged, multi-session & NO `TASKS.md` | Step 3 (Red-Team) | **Step 4: Slice Tickets** | Stay in Chat 1 |
| `TASKS.md` has unchecked ticket `T<N>` (or single-session approved `PLAN.md`) and build not finished | Step 4 (Slice) or previous ticket | **Step 5: Build `T<N>`** | **Open a FRESH chat** |
| All tickets done OR implementation diff exists in `git status` awaiting review | Step 5 (Build) | **Step 6: Audit** | **Open a FRESH chat** |
| Audit passed & user ready to wrap up / ship | Step 6 (Audit) | **Step 7: Close Loop** | Build chat (before `/clear`) |

## Step 3: Copy-Paste Prompt Templates (ALWAYS Pre-Fill Real Values!)

**CRITICAL RULE:** NEVER leave `<slug>`, `<docs>`, or `<T#>` as raw placeholders when you already know the real values from Step 1! Substitute the actual `<slug>` (e.g. `missions-kanban`), actual `<docs>` (`docs` or `docs/docs`), and actual next ticket ID (`T1`, `T2`, etc.) directly into the fenced ` ```text ` prompt block so the user can literally copy and paste it with zero edits.

### Step 1 — Align (Chat 1)
```text
/grill-with-docs — Feature slug: <slug>. Goal: <1-sentence goal>. Use /architect to shape clean boundaries and illegal-state-preventing types. Register <slug> in <docs>/ROADMAP.md, update <docs>/GLOSSARY.md, and record only cross-cutting decisions in <docs>/adr/. Do not edit implementation code. At the end, give me the exact copy-paste prompt for Step 2.
```

### Step 2 — Spec & Plan (Stay in Chat 1)
```text
/to-spec — Feature slug: <slug>. Turn our aligned decisions into <docs>/features/<slug>/SPEC.md (including key invariants and test seams) and write the full implementation plan in <docs>/features/<slug>/PLAN.md following <docs>/prompts/planning.md. Stop once both files are written and wait for my approval. Do not touch implementation files. At the end, give me the exact copy-paste prompt for Step 3 (fresh chat).
```

### Step 3a — Red-Team Plan (Open a FRESH Chat)
```text
Read <docs>/prompts/critical-plan-review.md and follow it strictly to red-team <docs>/features/<slug>/SPEC.md and <docs>/features/<slug>/PLAN.md against the real codebase and <docs>/GOTCHAS.md. Do not write implementation code. At the end, give me the exact copy-paste prompt to merge accepted findings back into Chat 1.
```

### Step 3b — Merge Review Findings into Plan (Back in Chat 1)
```text
Incorporate the accepted Critical and Major findings from our Critical Plan Review into <docs>/features/<slug>/SPEC.md and <docs>/features/<slug>/PLAN.md, log the verdict and mitigations in PLAN.md, and confirm readiness for Step 4 (/to-tickets) or Step 5 (if single-session). Give me the exact copy-paste prompt for the next step.
```

### Step 4 — Slice into Vertical Tickets (Stay in Chat 1, multi-session only)
```text
/to-tickets — Feature slug: <slug>. Split <docs>/features/<slug>/SPEC.md and <docs>/features/<slug>/PLAN.md into vertical tracer-bullet tickets saved in <docs>/features/<slug>/TASKS.md with explicit blocking edges, disjoint Owned Files per ticket, and verification commands. At the end, give me the exact copy-paste prompt to build T1 in a fresh chat.
```

### Step 5 — Build Next Ticket (Open a FRESH Chat per ticket)
```text
/implement — Execute Ticket <T#> from <docs>/features/<slug>/TASKS.md following <docs>/features/<slug>/SPEC.md, <docs>/features/<slug>/PLAN.md, and AGENTS.md. Use /tdd (plus property-based-testing for critical invariants), run /unslop, stay strictly inside <T#>'s Owned Files, do not add unapproved dependencies, and paste literal verification output. At the end, give me the exact copy-paste prompt for the next ticket (or Step 6 Audit if this is the final ticket).
```
*(If single-session with no `TASKS.md`, replace `Execute Ticket <T#> from <docs>/features/<slug>/TASKS.md` with `Implement <docs>/features/<slug>/PLAN.md`.)*

### Step 6 — Fresh Pre-Commit Audit (Open a FRESH Chat before committing)
```text
/code-review — Run a full pre-commit audit using /blast-radius, /interrogate, and <docs>/prompts/production-readiness-review.md against <docs>/features/<slug>/SPEC.md, <docs>/features/<slug>/TASKS.md, AGENTS.md, <docs>/GOTCHAS.md, and MARKDOWN_RULES.md. Run bash .agents/skills/security-sast-fix/scripts/security-scan.sh . (paired with security-audit), fix any confirmed vulnerabilities, use read-only git commands only, paste literal check output, end with Could not verify, provide a Conventional Commits v1.0.0 commit message, and give me the exact copy-paste prompt for Step 7.
```

### Step 7 — Close Loop & Prune Memory (Build Chat, before `/clear`)
```text
/retro and /meditate — Review what slowed us down or failed repeatedly during <slug>. Push recurring traps UP the Trust Pyramid into types, lints, or tests, prune stale prose from <docs>/GOTCHAS.md, and mark <slug> as Done in <docs>/ROADMAP.md.
```

### Escape Hatch — Case D Autonomous Fast-Track (If User Wants Zero Back-and-Forth Right Now)
```text
/fast-ship — Case D (no back and forth) for <slug>. Read <docs>/features/<slug>/ (if present), AGENTS.md, README.md, <docs>/GLOSSARY.md, <docs>/GOTCHAS.md, and CodeGraph neighbors to fill any missing gaps without asking questions. Implement end-to-end, run /unslop and all allowed checks, paste literal output, list Assumptions Made, and provide a Conventional Commits v1.0.0 message.
```

## Step 4: Mandatory Output Format (Short, Actionable, Zero Fluff)

Always reply in these exact 4 tight parts:

1. **Where you are:** Case (`A`, `B`, `C`, or `D`), active `<slug>`, and what artifacts already exist (e.g. `SPEC.md + PLAN.md exist, no review verdict yet -> Step 3 of 7`).
2. **Which chat to use:** **Stay in this chat** OR **Open a FRESH chat** (bolded clearly).
3. **Copy-paste next prompt:** One fenced ` ```text ` block with real `<slug>`, `<docs>`, and `<T#>` ALREADY FILLED IN so the user just clicks Copy and pastes.
4. **Optional shortcut (1 line):** Only if helpful (e.g., *"Want zero back-and-forth instead? Paste the Case D `/fast-ship` prompt"* or a matching non-Case-C skill).
