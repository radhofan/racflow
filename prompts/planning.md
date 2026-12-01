<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Prompt 1: Planning

Use this prompt before touching any implementation code on non-trivial or architectural work. It forces the agent to inspect the real codebase, read `docs/GOTCHAS.md` and `docs/GLOSSARY.md`, map every requirement to testable acceptance criteria, and stop for approval.

## Prompt Text

Write a detailed implementation plan before touching any code. Stop once the plan is published and wait for my approval. Do not edit implementation files.

Scope and Inspection:
- Confirm the feature `<slug>` (short kebab-case name) and target folder `<docs>/features/<slug>/` (`docs/features/<slug>/`, or `docs/docs/features/<slug>/` in Kedro repos). Never overwrite another feature's folder.
- Read `AGENTS.md`, `README.md`, `<docs>/GOTCHAS.md`, `<docs>/GLOSSARY.md`, and `<docs>/ROADMAP.md` (if present) first.
- State the target project or service and the exact files you expect to touch or create.
- Judge size from the files in the diff (3 or fewer named files, non-breaking, is Bounded; anything larger or unnamed is Architectural).
- Inspect the real codebase first and verify every symbol, path, and dependency. Never invent APIs, package versions, or runtime assumptions.
- Write `<docs>/features/<slug>/SPEC.md` (requirements, feature-local decisions, test seams, acceptance criteria) and `<docs>/features/<slug>/PLAN.md` (exact target files, flow, step-by-step diff sketch, risks, and verification strategy), and register `<slug>` in `<docs>/ROADMAP.md`.
- Map every requirement directly to a concrete vertical slice, a named test seam, and a testable acceptance criterion.

Risk Analysis and Architecture:
- List applicable edge cases, failure modes, race conditions, security risks, and potential regressions.
- Follow the Ponytail ladder (YAGNI -> existing codebase utilities -> standard library -> native platform APIs -> installed dependencies -> minimum working code). Preserve existing behavior and avoid speculative abstractions.
- Define explicit validation, error handling, safe retries or idempotency, and rollback or recovery where relevant.
- Flag any approval gates required (schema migrations, public API changes, new dependencies, infrastructure changes, or deprecated UI snapshots).

Verification Strategy:
- Define exactly how each acceptance criterion will be verified: automated tests where a test harness exists, or exact manual smoke checks and CLI commands.
- Do not add new test dependencies without asking first.
- Explicitly list all unresolved assumptions, limitations, and remaining risks. Label every open assumption as the user's call.

Presentation:
- If an interactive HTML artifact tool is available and `prompts/plan-template.html` exists, follow its layout (summary, file table, flow diagram, step-by-step diff sketch, choices, and risks table). If the plan contains secrets or sensitive client data, ask before publishing.
- Otherwise, write the exact same sections as a clean Markdown plan (following `MARKDOWN_RULES.md` if saved in the repo) and stop once it is published.
- End your response with a `Next Step (Copy-Paste)` section telling the user to open a **FRESH chat** for Step 3 (Critical Plan Review) and providing a fenced ready-to-paste prompt with the real `<slug>` and `<docs>` path already filled in.
