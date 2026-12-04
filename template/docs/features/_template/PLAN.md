<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Implementation Plan: Feature Name

Feature slug: `<slug>`
Origin: `ORIGIN.md`
Spec: `SPEC.md`
Status: Draft (awaiting approval and red-team review)

Concrete implementation plan produced in Step 2 (`prompts/planning.md`) and challenged in Step 3 (`prompts/critical-plan-review.md`). Do not touch implementation files until this plan is approved.

## Target Files

| File | Action | Purpose |
|---|---|---|
| `path/to/file` | New or Changed | exact responsibility |

## Key Flow and Design

Describe the request, state, or data flow concisely in plain prose. Explain how this follows the Ponytail ladder (existing utils and stdlib first, zero speculative abstractions).

## Step-by-Step Changes

1. Step 1: exact files, behavioral change, and check.
2. Step 2: exact files, behavioral change, and check.

## Risks, Edge Cases, and Rollback

| Risk | Severity | Mitigation and Undo Plan |
|---|---|---|
| Example risk | Major | mitigation and how to roll back safely |

## Verification Strategy

- Implements every row of `SPEC.md` `Verification Surface`; no acceptance criterion is left without a command or harness.
- Automated checks to run (existing test harness, lint, typecheck).
- Runtime harness to build or reuse for `runtime-web` / `runtime-native` rows (becomes ticket `T0` when missing).
- Open assumptions requiring user sign-off.

## Step 3 Red-Team Review Log

Record the fresh-chat `critical-plan-review.md` verdict and accepted mitigations here before slicing or coding.

- Verdict: Pending
- ORIGIN -> SPEC drift: Not yet checked (every `R` ID covered or approved-cut; `check-traceability.sh --stage spec` output pasted here)
- Critical or Major findings addressed: None yet
- Residual risks: None recorded yet
