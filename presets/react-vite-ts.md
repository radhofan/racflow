<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Stack Preset: React Vite TypeScript

Drop-in `AGENTS.md` section for React + Vite + TypeScript frontends following Radhofan's `color_analyst_mock` conventions.

## Structure (non-negotiable)

- Feature code lives in `src/features/<feature>/`, shared code in `src/shared/`, and domain types/constants in `src/domain/`.
- Import through the `@/` path alias rather than deep relative paths.
- Never delete replaced screens; move them to `src/_unused/` (or `deprecated/`).
- Keep heavy ML or backend scoring logic out of the frontend; proxy backend API calls through Vite's `/api` proxy.

## Allowed Commands and Verification Stack (React Vite)

- Allowed: `npm run typecheck`, `npm run lint`, `npm test`, `npm run build`, `npx playwright test`, `npx stryker run --mutate <changed-files>`, and `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep` + `codeql` + `osv-scanner` + `gitleaks`). Run `npm run typecheck` after every code change.
- Property-based testing: prefer `fast-check` with `Vitest` for pure domain scoring, color math, and state transition invariants in `src/domain/`.
- Secrets stay in gitignored `.env`, with placeholders in `.env.example`. Never put real secrets into `VITE_` variables because Vite bundles them into the client.
