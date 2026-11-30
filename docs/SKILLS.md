<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Skills Inventory

All 59 skills live locally inside `.agents/skills/` and are exposed to Claude Code through the relative symlink `.claude/skills -> ../.agents/skills`. Skills are never installed globally into an agent directory. Every skill is subordinate to `AGENTS.md` (especially read-only git, NEVER RESTORE, clean root, and `MARKDOWN_RULES.md`).

## Matt Pocock Engineering Skills (20)

Sourced from `mattpocock/skills` (`aihero.dev`, MIT License). User-invoked skills orchestrate the main flow; model-invoked skills carry reusable engineering discipline.

| Skill | Invocation | What it does<img width="410" height="0"> |
|---|---|---|
| `ask-matt` | User | routes you to the right skill or flow for your current situation |
| `grill-with-docs` | User | relentless design interview that updates `GLOSSARY.md` and ADRs inline |
| `to-spec` | User | synthesizes the current discussion into a spec with test seams |
| `to-tickets` | User | splits a spec into vertical tracer-bullet tickets with blocking edges |
| `implement` | User | builds a spec or ticket with `/tdd` and closes with `/code-review` |
| `implement-spec` | User | orchestrates parallel implementer subagents across a spec ticket graph |
| `wayfinder` | User | maps huge multi-session fog as decision questions before building |
| `improve-codebase-architecture` | User | scans for deep-module opportunities and produces a visual HTML report |
| `triage` | User | moves issues through triage roles into agent-ready tickets |
| `retro` | User | reviews a finished session and improves agent environment and checks |
| `setup-matt-pocock-skills` | User | configures issue tracker, triage labels, and doc layout for a repo |
| `tdd` | Model | vertical-slice red-green-refactor test-driven development |
| `diagnosing-bugs` | Model | disciplined feedback loop for hard bugs and performance regressions |
| `code-review` | Model | two-axis parallel diff review checking Standards and Spec compliance |
| `codebase-design` | Model | deep-module design vocabulary (small interfaces, testable seams) |
| `domain-modeling` | Model | sharpens domain terms and maintains `GLOSSARY.md` and ADRs |
| `prototype` | Model | builds throwaway HTML or UI variation prototypes to settle questions |
| `research` | Model | investigates primary sources in a background agent and saves cited MD |
| `pr` | Model | shapes pull request summaries with visuals, proof, and merge-danger call |
| `wizard` | Model | generates interactive bash wizards for human-only setup or cutover steps |

## Matt Pocock Productivity, In-Progress, and Misc Skills (19)

| Skill | Bucket | What it does<img width="410" height="0"> |
|---|---|---|
| `grill-me` | Productivity (User) | relentless design interview for non-code plans or decisions |
| `grilling` | Productivity (Model) | reusable interview primitive behind all grilling skills |
| `handoff` | Productivity (User) | compacts a session into a portable handoff doc for another harness |
| `teach` | Productivity (User) | multi-session interactive teaching workspace |
| `to-questionnaire` | Productivity (User) | builds an async Markdown questionnaire for a stakeholder decision |
| `wait-what` | Productivity (User) | re-explains a confusing message using `GLOSSARY.md` vocabulary |
| `writing-for-agents` | Productivity (Model) | guidelines for authoring concise skills, `AGENTS.md`, and routed docs |
| `chief-of-staff` | In-progress | delegation and coordination helper |
| `claude-handoff` | In-progress | Claude-specific session handoff helper |
| `loop-me` | In-progress | iterative loop workflow helper |
| `setup-ts-deep-modules` | In-progress | sets up `dependency-cruiser` module boundaries for TypeScript |
| `software-factory` | In-progress | automated runner, tracker, and observability factory patterns |
| `writing-beats` | In-progress | narrative beat structuring helper |
| `writing-fragments` | In-progress | draft fragment assembly helper |
| `writing-shape` | In-progress | document structure and pacing helper |
| `git-guardrails-claude-code` | Misc | Claude Code hook installer blocking dangerous git commands |
| `migrate-to-shoehorn` | Misc | migrates test `as` casts to `@total-typescript/shoehorn` |
| `scaffold-exercises` | Misc | scaffolds exercise directories with problems and solutions |
| `setup-pre-commit` | Misc | sets up Husky, lint-staged, Prettier, typecheck, and tests |

## Obra Superpowers Skills (11)

Sourced from `obra/superpowers` (MIT License), curated as referenced by `vaibhav-space/my-ai-coding-workflow#superpowers`. Git-mutating upstream skills (`using-git-worktrees`, `finishing-a-development-branch`) are intentionally omitted to honor Radhofan's read-only git rule.

| Skill | Role in Workflow<img width="450" height="0"> |
|---|---|
| `using-superpowers` | workflow metacontroller establishing discipline at session start |
| `brainstorming` | explores user intent, alternatives, and design before plan authoring |
| `writing-plans` | authors structured, measurable implementation plans |
| `executing-plans` | executes approved plans phase by phase with checkpoints |
| `systematic-debugging` | enforces 4-step root-cause tracing before touching code on failures |
| `test-driven-development` | enforces strict Red -> Green -> Refactor discipline for logic |
| `verification-before-completion` | mandates fresh terminal evidence before claiming any check passed |
| `requesting-code-review` | checks diff for spec compliance, scope creep, and cleanliness |
| `receiving-code-review` | verifies incoming review comments against real code before changing |
| `dispatching-parallel-agents` | coordinates independent read or build subagents cleanly |
| `subagent-driven-development` | executes multi-task specs through isolated worker subagents |

## Security, UI Design, Titstack, and Radhofan Skills (9)

| Skill | Source | What it does<img width="380" height="0"> |
|---|---|---|
| `im-lost` | Radhofan | universal router: scans this repo's `.agents/skills/`, `AGENTS.md`, and active features, classifies Case A/B/C, and gives the exact next command and prompt |
| `security-audit` | Cloudflare (`security-audit-skill`, MIT) | trust-boundary security guidance, vulnerability hunting, and full audit workflow across web, API, mobile, cloud, and LLM apps |
| `security-sast-fix` | Radhofan | runs `semgrep` and `codeql` via `scripts/security-scan.sh`, triages alerts with `security-audit`, fixes confirmed bugs, and re-scans |
| `ui-ux-pro-max` | NextLevelBuilder (`ui-ux-pro-max-skill`, MIT) | searchable UI/UX design intelligence (styles, palettes, typography, UX guidelines, and 23 stack references including Flutter, React, Next.js, shadcn) |
| `impeccable` | Paul Bakaus (`impeccable`, Apache 2.0) | frontend craft, critique, polish, hierarchy, typography, motion, accessibility, and design-system documentation |
| `ai-project-manager` | `titstack` (MIT) | maintains `SPEC.md`, `ROADMAP.md`, and `TASKS.md` across phases |
| `pr-readiness` | Radhofan (adapted from `titstack`) | read-only git readiness gate checking diff, tests, docs, and blockers |
| `production-readiness-review` | Radhofan (adapted from Vaibhav) | Stage 3 fresh-context diff and SAST audit with literal output and `Could not verify` |
| `markdown-rules` | Radhofan | enforces `MARKDOWN_RULES.md` and 838px full-width table spacers |

## Adding Stack-Specific Skills to a Project

Keep stack-specific external skills (such as `ui-ux-pro-max`, `anti-ui-slop`, `dart-flutter-patterns`, or `mobile-design`) inside the individual project's `.agents/skills/` and track their upstream source and hash in that project's `skills-lock.json`. Run `./scripts/sync-skills.sh <project>` after adding skills so `.claude/skills` stays linked.
