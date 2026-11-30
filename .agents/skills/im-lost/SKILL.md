---
name: im-lost
description: Universal workflow router when you are lost or unsure what to do or which installed skill to run next. Inspects this repo's AGENTS.md, active features in ROADMAP.md, and every skill in .agents/skills/, classifies Case A/B/C, and gives you the exact next command and ready-to-paste prompt.
disable-model-invocation: true
---

# I'm Lost (Universal Workflow Router)

Use `/im-lost` whenever you forget the workflow, forget what skills are installed in this repository, or are unsure what step or chat comes next.

**Read-only mode:** Never edit application code or run git write commands during `/im-lost`. Your only job is to orient the user and hand them the exact next command.

## Step 1: Inspect the Current Repo First

Before recommending anything, inspect:

1. `AGENTS.md` (to know project-specific rules, allowed commands, and docs directory: `docs/` vs `docs/docs/`).
2. `<docs>/ROADMAP.md` and `<docs>/features/` (to see if the user already has an active Case C `<slug>` in progress).
3. All skills actually installed in this repo by reading the `name` and `description` frontmatter of `.agents/skills/*/SKILL.md` (so you include both universal workflow skills AND project-specific skills such as `figcraft` or `dart-flutter-patterns`).
4. Before recommending a specific skill, read that skill's `SKILL.md` so you never misdescribe what it does.

## Step 2: Classify the Task Size (Case A / B / C)

| Case | Name | When it applies | What to do |
|---|---|---|---|
| **Case A** | `Spike` | Quick question, investigation, or feasibility check | Just ask normally (use `codegraph_explore` / `codegraph explore` first). 2 to 3 sentence answer. |
| **Case B** | `Bounded` | Bugfix or small non-breaking change in **1 to 3 named files** | Just ask normally. Agent reads `GOTCHAS.md`, makes a surgical edit, runs checks, and pastes output. |
| **Case C** | `Architectural` | New feature, **more than 3 files**, unnamed files, schema/API/breaking change | Pick a `<slug>` in `<docs>/features/<slug>/` and run the 7-step flow below. |

## Step 3: Route to the Exact Next Skill or Step

### Case C: Feature-Scoped 7-Step Flow

1. **Align (Chat 1):** `/grill-with-docs` (or `/wayfinder` for huge multi-session fog, `/prototype` for runnable design questions). Picks `<slug>`, registers in `ROADMAP.md`, updates `GLOSSARY.md`.
2. **Spec + Plan (Chat 1, same chat):** `/to-spec` + `<docs>/prompts/planning.md` → writes `<docs>/features/<slug>/SPEC.md` and `PLAN.md`, stops for approval.
3. **Red-Team Plan (Chat 2, FRESH chat):** `<docs>/prompts/critical-plan-review.md` → audits `features/<slug>/SPEC.md` + `PLAN.md` against real code and `GOTCHAS.md`.
4. **Slice (Chat 1, only if multi-session):** `/to-tickets` → writes `features/<slug>/TASKS.md` with blockers and disjoint Owned Files.
5. **Build (Chat 3, FRESH chat per ticket):** `/implement` or `/tdd` strictly inside the ticket's Owned Files.
6. **Audit (Chat 4, FRESH chat before user commits):** `/code-review` + `<docs>/prompts/production-readiness-review.md` + `security-sast-fix` (`semgrep` + `codeql`) + `security-audit`.
7. **Close Loop (before clearing build chat):** `/retro` + add repeat traps to `GOTCHAS.md`.

### Common Non-Feature Situations

- **Need to locate code / trace callers:** `codegraph_explore` MCP or `codegraph explore "<query>"` (before `grep`/`find`).
- **Stubborn bug or regression:** `diagnosing-bugs` or `systematic-debugging`.
- **Security scan, vulnerability fix, or pen-test:** `security-sast-fix` (`bash .agents/skills/security-sast-fix/scripts/security-scan.sh .`) + `security-audit`.
- **Frontend UI design, polish, or critique:** `ui-ux-pro-max` + `impeccable` (plus any project UI skills like `figcraft`, `mobile-design`, `anti-ui-slop` — always obeying `AGENTS.md` UI rules).
- **Writing or updating Markdown / `README.md`:** `markdown-rules` + `<docs>/README_GUIDE.md`.
- **Codebase getting messy:** `/improve-codebase-architecture` + `codebase-design`.
- **Switching chats / tools / context full (~150k tokens):** Check phase boundary (`Continue` → `/clear` → `/handoff` → Subagent → `/compact`).
- **Agent explanation didn't make sense:** `/wait-what`.
- **Matt Pocock flow deep dive:** `/ask-matt`.

## Step 4: Output Format (Keep It Short)

Lead with the answer in 4 tight parts:

1. **Where you are:** Case (`A`, `B`, or `C`) + active `<slug>` if any.
2. **Which chat to use:** Stay in this chat OR open a fresh chat.
3. **Recommended skill(s):** 1 to 2 exact skills from `.agents/skills/` (including any relevant project-specific skills found in this repo) with a 1-line reason.
4. **Copy-paste next prompt:** One exact prompt the user can send right now.
