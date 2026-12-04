<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Feature Spec: Feature Name

Feature slug: `<slug>`
Origin: `ORIGIN.md`
Status: Draft

Canonical specification of what this feature must do, its boundaries, feature-local decisions, and testable acceptance criteria. Keep repo-wide domain terms in `docs/GLOSSARY.md` and cross-cutting decisions in `docs/adr/`.

## Problem

Describe the problem this feature solves and why it matters.

## Users and Scope

Identify who uses this feature and what is explicitly in scope.

## Requirement Coverage

Every `R` ID from `ORIGIN.md` appears here exactly once. `Deferred` and `Dropped` rows are invalid without the user's explicit approval (date plus a short quote of their words). An agent never narrows scope on its own: it shows the user a Scope Delta list and waits for approval.

| ID | Status | Where / Target | Approval |
|---|---|---|---|
| R1 | In Scope | Required Behavior: first bullet | - |
| R2 | Deferred | `<follow-up-slug>` | Approved: YYYY-MM-DD "defer R2 to v2" |
| R3 | In Scope | Existing Capability Inventory | - |

## Existing Capability Inventory

When this feature replaces or rebuilds an existing subsystem, list every capability the old one offers today (components, commands, options, formats). Each one is `Carried Over`, `Deprecated` (user-approved), or `N/A`. Write a single `N/A` row when nothing is replaced.

| Capability | Status | Approval |
|---|---|---|
| Existing capability name | Carried Over | - |

## Required Behavior

- Describe observable user and system behavior.
- Define error, empty, loading, and recovery behavior where applicable.

## Feature-Local Decisions

Record decisions settled during `/grill-with-docs` that apply only to this feature (promote cross-cutting repo decisions to `docs/adr/`).

| Decision | Choice | Rationale |
|---|---|---|
| Example decision | replace with settled choice | short why |

## Architecture and Test Seams

- Describe the modules, data ownership, and interfaces this feature touches.
- Name the exact module seams where automated tests or smoke checks will verify behavior.

## Verification Surface

Decide **now** how every acceptance criterion will be proven, so no build session discovers at the end that it cannot verify its work. Surfaces: `unit`, `integration`, `runtime-web`, `runtime-native`, `manual`. If no harness exists yet, set `Harness Exists` to `No (T0)` and Step 4 adds that harness ticket first. `manual` rows need `Approved:` from the user.

| Criterion | Surface | Command / Harness | Harness Exists |
|---|---|---|---|
| AC1 | unit | `npm test -- feature` | Yes |
| AC2 | runtime-native | `npm run verify:native -- <slug>` | No (T0) |

## Non-Goals

- List adjacent work intentionally left out. Anything here that came from `ORIGIN.md` must also be a `Deferred` or `Dropped` row above.

## Acceptance Criteria

- AC1: observable, testable outcome mapped to a `Verification Surface` row.
