<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Stack Preset: React Vite TypeScript

Drop-in `AGENTS.md` section for React + Vite + TypeScript frontends following Radhofan's `color_analyst_mock` conventions.

## Structure (non-negotiable)

- Feature code lives in `src/features/<feature>/`, shared code in `src/shared/`, and domain types/constants in `src/domain/`.
- Import through the `@/` path alias rather than deep relative paths.
- Never delete replaced screens; move them to `src/_unused/` (or `deprecated/`).
- Keep heavy ML or backend scoring logic out of the frontend; proxy backend API calls through Vite's `/api` proxy.

## Allowed Commands (React Vite)

- Allowed: `npm run typecheck`, `npm run lint`, `npm test`, `npm run build`. Run `npm run typecheck` after every code change.
- Secrets stay in gitignored `.env`, with placeholders in `.env.example`. Never put real secrets into `VITE_` variables because Vite bundles them into the client.
