<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Skills Inventory

All 84 skills live locally inside `.agents/skills/` and are exposed to Claude Code through the relative symlink `.claude/skills -> ../.agents/skills` (and via `.agents/plugin/` for zero-touch remote/plugin sessions). Every skill is subordinate to `AGENTS.md` (especially read-only git, NEVER RESTORE, Conventional Commits v1.0.0, clean root, and Split-Mode `MARKDOWN_RULES.md`).

## Skill Loading (Context Budget)

Only `skill-router`, `humanizer`, and `context7` are model-invoked, so theirs are the only skill descriptions in the agent's always-on context (about 1 KB together). Every other skill sets `disable-model-invocation: true`:

- Users still run any skill by typing `/<name>`.
- The agent reads `.agents/skills/skill-router/SKILL.md` (a compact index of all skills), picks the one that fits, and reads only that skill's `SKILL.md`. Hidden skills cannot be loaded through the Skill tool, so the router loads them with a plain file read.
- Caveman voice is on by default through `AGENTS.md` (the agent reads `caveman/SKILL.md` once per session); `stop caveman` or `normal mode` turns it off, `/ultracave` and `/megacave` change intensity.
- `humanizer` auto-runs on text humans read outside chat (docs, README, PR and commit bodies, UI copy); only its description is always loaded, the 33 KB body loads when it runs; `context7` auto-runs on library and framework API questions.
- `using-superpowers` no longer forces a skill invocation before every response; its racflow override defers to the router.
- The long `AGENTS.md` sections (Trust Pyramid, full Case D steps, Case B/C contracts) live verbatim in `.agents/skills/skill-router/reference/workflow-rules.md` and are read on demand.
- `scripts/init-project.sh --upgrade-defaults` adds `disable-model-invocation: true` in place to already-installed racflow skills without overwriting local edits.

The `Invocation` columns below record each upstream skill's original design.

## Lauren Tan (`@poteto`) Skills — `pstack`, `how`, and `brainmaxxing` (10)

Adapted from `cursor/plugins` (`plugins/pstack`), `poteto/how`, and `poteto/brainmaxxing` (all MIT License), harmonized with CodeGraph-first navigation and Radhofan's strict read-only git boundary.

| Skill | Upstream Source | What it does |
|---|---|---|
| `poteto-mode` | `pstack` | goal-driven playbook router (`feature`, `bug-fix`, `perf-issue`, `investigation`, `eval`) with mandatory proof |
| `how` | `poteto/how` + `pstack` | deep senior-engineer subsystem explanation (CodeGraph-first) + parallel `--critique` mode |
| `why` | `pstack` | read-only git archaeology (`git log`/`show`/`blame`), ADR, and `GOTCHAS.md` intent tracer |
| `architect` | `pstack` | designs deep module boundaries, illegal-state-preventing types, and state machines before coding |
| `arena` | `pstack` | spawns 2–3 isolated subagents on a contested design brief and blind-cross-judges the winner |
| `unslop` | `pstack` | strips AI-generated bloat (narrating comments, speculative wrappers, dead guards, filler prose) |
| `blast-radius` | `pstack` | maps indirect callers (`codegraph callers`), shared state, and one-way vs two-way merge danger outside the diff |
| `interrogate` | `pstack` | adversarial diff review hunting concrete boundary, concurrency, auth, and test-oracle failures |
| `benchmark-checklist` | `pstack` | vets performance and ML metrics (*explain the number*: baseline, spread, warmups, confounds) |
| `meditate` | `poteto/brainmaxxing` | audits `AGENTS.md` / `GOTCHAS.md`, promotes recurring prose traps UP the Trust Pyramid into types/lints/tests, and prunes bloat |

## Multi-Layer Verification & Security Skills (6)

| Skill | Source | What it does |
|---|---|---|
| `security-audit` | Cloudflare (`security-audit-skill`, MIT) | trust-boundary security guidance, vulnerability hunting, and 6-phase audit workflow across web, API, mobile, cloud, and LLM apps |
| `security-sast-fix` | Radhofan | runs Tier 1 `security-scan.sh` (`semgrep`, `codeql`, `osv-scanner`, `gitleaks`), triages with `security-audit`, fixes confirmed issues, and re-scans |
| `property-based-testing` | Radhofan | Tier 2 PBT invariants & auto-shrinking for TS (`fast-check`), Python (`Hypothesis` + `Pandera.strategy()`), and Dart (`glados`) |
| `dynamic-verify` | Radhofan | Tier 2 loopback-only dynamic verification: `Schemathesis` (FastAPI/OpenAPI fuzzing), `Playwright` E2E, Flutter `integration_test`, `Nuclei`/`OWASP ZAP` |
| `formal-spec-check` | Radhofan | Tier 3 opt-in lightweight formal verification: `Quint` (TLA+/Apalache state machines), `CrossHair` (Python Z3 symbolic execution), `z3-solver` |
| `mutation-testing` | Radhofan | Tier 3 diff-scoped mutation testing (`StrykerJS`, `mutmut`, `mutation_test`) verifying tests actually fail when changed domain logic breaks |

## Matt Pocock Engineering Skills (20)

Sourced from `mattpocock/skills` (`aihero.dev`, MIT License). User-invoked skills orchestrate the Idea-to-Ship main flow; model-invoked skills carry reusable engineering discipline.

| Skill | Invocation | What it does |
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
| `pr` | Model | shapes Conventional Commits PR summaries with visuals, proof, and merge-danger call |
| `wizard` | Model | generates interactive bash wizards for human-only setup or cutover steps |

## Matt Pocock Productivity, In-Progress, and Misc Skills (19)

| Skill | Bucket | What it does |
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

| Skill | Role in Workflow |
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

## UI Design, Titstack, and Radhofan Core Skills (8)

| Skill | Source | What it does |
|---|---|---|
| `case-a` | Radhofan | Case A (`Quick`): merged Spike + Bounded — quick probe or isolated non-breaking surgical fix in 1 to 3 named files |
| `case-b` | Radhofan | Case B (`Fast Ship`, alias `/fast-ship`): Case D scope in one autonomous pass with zero back-and-forth, Requirement Ledger, and `Assumptions Made` |
| `case-c` | Radhofan | Case C (`Propose & Fix`): read-only investigation -> one in-chat proposal (root cause, files, fix, verification, scope delta) -> same-chat fix and verify |
| `case-d` | Radhofan | Case D (`Architectural`, formerly Case C): Step 0–7 Idea-to-Ship flow with verbatim `ORIGIN.md` ledger, `scripts/check-traceability.sh` gate, `Todo`->`Built`->`Verified` tickets, two-strike blocker rule, and proof-level vocabulary |
| `im-lost` | Radhofan | universal router: scans `.agents/skills/`, `AGENTS.md`, active `ORIGIN.md`/`SPEC.md`/`TASKS.md`, and the traceability gate; classifies Case A/B/C/D and outputs a pre-filled copy-paste prompt |
| `fast-ship` | Radhofan | alias for `/case-b` (Case B: Fast Ship) |
| `ui-ux-pro-max` | NextLevelBuilder (`ui-ux-pro-max-skill`, MIT) | searchable UI/UX design intelligence (styles, palettes, typography, UX guidelines, and 23 stack references) |
| `impeccable` | Paul Bakaus (`impeccable`, Apache 2.0) | frontend craft, critique, polish, hierarchy, typography, motion, accessibility, and design-system docs |
| `ai-project-manager` | `titstack` (MIT) | maintains `SPEC.md`, `ROADMAP.md`, and `TASKS.md` across phases |
| `pr-readiness` | Radhofan (adapted from `titstack`) | read-only git readiness gate with blast radius, Tier 1 security, docs check, and Conventional Commits v1.0.0 message |
| `production-readiness-review` | Radhofan (adapted from Vaibhav) | Stage 3 fresh-context diff & Tier 1–3 audit with literal output, `Could not verify`, and Conventional Commits v1.0.0 |
| `markdown-rules` | Radhofan | enforces Split-Mode `MARKDOWN_RULES.md` (Landing Page `README.md` + crisp `docs/*.md`) |
| `skill-router` | Radhofan | the only model-invoked skill: compact index of every skill; loads the single fitting `SKILL.md` on demand and holds the full workflow-rules reference |

## Default-On Helpers (5)

| Skill | Source | What it does |
|---|---|---|
| `caveman` | `JuliusBrussee/caveman` (MIT) | default terse chat voice: answer first, no filler, payload verbatim; normal prose for anything persisted |
| `ultracave` | `JuliusBrussee/caveman` (MIT) | maximum-compression caveman variant (`/ultracave`, `/caveman ultra`) |
| `megacave` | `JuliusBrussee/caveman` (MIT) | Classical Chinese caveman variant (`/megacave`, `/caveman wenyan`) |
| `humanizer` | `blader/humanizer` (MIT) | rewrites AI-sounding prose; auto-loads for docs, PR and commit bodies, and UI copy (labels, empty states, errors, onboarding) |
| `context7` | `upstash/context7` `find-docs` (MIT) | current library docs via `npx ctx7@latest library` then `docs`; auto-loads on library questions |

## Adding Stack-Specific Skills to a Project

Keep stack-specific external skills (such as `figcraft`, `dart-flutter-patterns`, or `mobile-design`) inside the individual project's `.agents/skills/` and track their upstream source and hash in that project's `skills-lock.json`. Run `./scripts/sync-skills.sh <project>` after adding skills so `.claude/skills` stays linked.
