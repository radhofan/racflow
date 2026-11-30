<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Gotchas

Mistakes the AI agent repeats in this repository. Add a line only after an agent misses the same thing twice, and keep each entry short and concrete. Planning (`prompts/planning.md`), critical plan review (`prompts/critical-plan-review.md`), and production readiness review (`prompts/production-readiness-review.md`) read this file before touching code.

## Repeat Traps

- Example (replace): never edit generated files in `dist/` or `build/`.
- Example (replace): new endpoints must call the shared auth guard before reading input.
