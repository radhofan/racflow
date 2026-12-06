---
name: dynamic-verify
description: Run local dynamic verification, API schema fuzzing (Schemathesis for FastAPI/OpenAPI/GraphQL), real UI end-to-end tests (Playwright / Flutter integration_test), and loopback-only DAST (Nuclei / OWASP ZAP baseline) against local dev instances — never probing deployed production endpoints.
disable-model-invocation: true
---

# dynamic-verify

Static checks prove code compiles; **dynamic verification** proves the live runtime actually handles real user flows, malformed HTTP payloads, and auth boundaries without crashing or leaking data.

## Strict Safety Boundary (Local Loopback Only)

- **ONLY target `localhost` / `127.0.0.1` / isolated local test containers** using dummy accounts and dummy data.
- **NEVER** run fuzzers, DAST scanners, or E2E load tests against production URLs, staging environments, external third-party APIs, or live user databases.
- **Flutter note:** Do not run `flutter run` or `flutter build` unless explicitly authorized by `AGENTS.md`. For Flutter apps (`WISH`), run API-first dynamic verification against the backend endpoints (Supabase Edge Functions / `WISH-AI` FastAPI) plus `flutter test` / approved `integration_test` commands.

## Verification Tracks by Stack

### 1. API Schema Fuzzing & Contract DAST (`Schemathesis` — Python FastAPI & OpenAPI/GraphQL)
Best ROI for `WISH-AI` FastAPI services (which expose `/openapi.json` automatically) and Next.js / Supabase OpenAPI endpoints:

```bash
# Against a locally running FastAPI service on loopback:
schemathesis run http://127.0.0.1:8000/openapi.json --checks all

# Or directly in-process against a FastAPI ASGI app inside pytest (no server needed!):
# schema = schemathesis.openapi.from_asgi("/openapi.json", app)
```
Catches: unhandled `5xx` crashes, schema/response drift, missing input validation, boundary integer/string crashes, and content-type errors.

### 2. Real User-Surface E2E (`Playwright` — Next.js & React/Vite)
Exercise the real browser path a user actually clicks (login -> form submit -> DB persistence -> reload -> assert rendered state + zero console/network `5xx` errors):

```bash
npx playwright test
```
Prefer deterministic fixtures, seeded test DBs, and explicit `data-testid` / ARIA role selectors over fragile CSS paths.

### 3. Loopback DAST Security Scan (`Nuclei` or `OWASP ZAP` Baseline)
For HTTP apps running locally on `127.0.0.1`:

```bash
# Lightweight template-based DAST (localhost only):
nuclei -u http://127.0.0.1:3000 -severity medium,high,critical

# Or Dockerized OWASP ZAP passive baseline scan (localhost only):
docker run --rm --network host ghcr.io/zaproxy/zaproxy:stable \
  zap-baseline.py -t http://127.0.0.1:3000
```

## Evidence Rules

- If a required tool (`schemathesis`, `playwright`, `nuclei`, `docker`) or local server cannot be run safely, write `BLOCKED` with the exact reason and place manual steps under `Could not verify`.
- Paste literal command output (with secrets redacted) showing tested endpoints/flows, failures caught, fixes applied, and clean re-run output.
