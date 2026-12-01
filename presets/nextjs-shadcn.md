<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Stack Preset: Next.js and shadcn/ui

Drop-in `AGENTS.md` section for Next.js App Router web apps following Radhofan's `finance_system_mock` conventions.

## Architecture and UI Rules (non-negotiable)

- Use `shadcn/ui` components only (`components/ui/`), added with `npx shadcn@latest add <component>`.
- Build custom reusable components in `components/ui/` from `shadcn/ui` primitives and theme tokens in `app/globals.css`. No second component library and no hand-written CSS files.
- Mobile first: no horizontal page scroll, cards instead of wide tables below `md`, full-screen sheets on phones, full-width primary buttons on phones.
- A reference screenshot gives data and layout order only, never colors, fonts, or styling; always render in the project's `shadcn/ui` theme.
- Keep site-local components in `app/<site>/_components/` and shared components in `components/`.

## Data and Database Rules

- Route all reads and writes through one `lib/data` abstraction implementing a shared `DataSource` contract for mock and real database adapters.
- Keep all fake/mock data in one file (`lib/data/mock.ts`). Never hardcode sample rows inside pages or components, and never put real personal names in mock data.
- Keep database schema (`db/schema.ts`) and migrations (`db/migrations/`) as the single source of truth. Never edit applied migration files.

## Allowed Commands and Verification Stack (Next.js)

- Allowed: `npm install` (when approved), `npm run lint`, `npm run build`, `npx tsc --noEmit`, `npx vitest run`, `npx playwright test`, `npx stryker run --mutate <changed-files>`, `quint typecheck/run/verify` (for high-stakes finance/approval state machines), `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep` + `codeql` + `osv-scanner` + `gitleaks`), `npx shadcn@latest add ...`, database migration/seed scripts, and `docker compose ...` for local services.
- Property-based testing: prefer `fast-check` inside `Vitest` for financial conservation invariants (debits = credits, integer-cent rounding, idempotency) and auth/RBAC checks.
- Keep secrets in `.env.local` (gitignored) and list every key with a safe placeholder in `.env.example`.
