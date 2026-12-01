<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Stack Preset: Flutter MVVM

Drop-in `AGENTS.md` section for Flutter apps following Radhofan's `WISH` conventions.

## Architecture (non-negotiable)

Follow the Flutter app architecture case study (MVVM + layered):

- `lib/ui/<feature>/widgets` holds views only. No business logic and no direct service or repository calls.
- `lib/ui/<feature>/view_models` holds ViewModels (`ChangeNotifier`), talking only to repositories and use cases.
- `lib/domain` holds models, rules, and use cases. Use `sealed class` + exhaustive `switch` and immutable fields so illegal states are unrepresentable.
- `lib/data/repositories` is the single source of truth per data type; `lib/data/services` holds raw API and SDK wrappers.
- `lib/config/dependencies.dart` handles DI wiring; `lib/routing` holds routes.
- A task is not done until every screen it touches conforms.

## Allowed Commands and Verification Stack (Flutter)

- Allowed: `flutter analyze`, `flutter test`, `flutter pub ...`, `dart run mutation_test <changed-domain-file>` (when installed), and `bash .agents/skills/security-sast-fix/scripts/security-scan.sh .` (`semgrep` + `osv-scanner` + `gitleaks`). Run tests only when needed for error diagnosis or final verification.
- Property-based testing: prefer `glados` (or `property_testing`) for `lib/domain/` invariants and serialization round-trips.
- Dynamic / API DAST: do not crawl Flutter UI binaries; run API-first `Schemathesis` / loopback checks against backend endpoints (Supabase Edge Functions / `WISH-AI` FastAPI) plus `flutter test` / approved `integration_test` commands.
- NEVER run `flutter run` or `flutter build`. The user runs and builds the app.
- Say explicitly when `flutter gen-l10n` is required unless the user allowed running it for that task.

## UI and Localization Rules

- Use theme and radius tokens strictly (for example `AppRadius`). Never invent hardcoded radii or override borders unless asked.
- Put every user-facing string in ARB l10n files (`lib/l10n/app_en.arb`, `lib/l10n/app_id.arb`) with matching keys. No hardcoded inline locale ternaries.
- Do not edit `build/`, `android/`, or `ios/` unless explicitly asked.
- Move replaced screens or assets to `deprecated/` mirroring the original path before rewriting them, and log them in `deprecated/README.md`.
- Check impact on Android and iOS app size and build flavors (`dev` vs `prod`) before adding a dependency or large asset.
