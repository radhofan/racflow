<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Prompt 2: Critical Plan Review

Use this prompt after Stage 1 produces a draft plan. Run it in a fresh chat or separate subagent (ideally with a second model) so the reviewer does not share the author's confirmation bias.

## Prompt Text

Act as an independent senior principal engineer conducting a rigorous, production-focused review of this implementation plan. Do not write implementation code.

Review Directives:
- Confirm the exact feature folder `<docs>/features/<slug>/` being reviewed and read `<docs>/features/<slug>/ORIGIN.md` **first**, then `SPEC.md`, `PLAN.md`, and (if present) `TASKS.md`.
- **Check ORIGIN -> SPEC drift first:** compare every `R` ID in `ORIGIN.md` against `SPEC.md` `Requirement Coverage`, and compare every existing capability of any replaced subsystem against `Existing Capability Inventory`. Any requirement or existing capability narrowed, deferred, or dropped without an explicit recorded user approval (`Approved: <date> "<quote>"`) is a **Critical** finding. Run `bash .agents/skills/case-d/scripts/check-traceability.sh <docs>/features/<slug>` and paste its literal output.
- Verify that `SPEC.md` `Verification Surface` assigns a real command or harness to every acceptance criterion (and marks missing runtime harnesses as `No (T0)` rather than leaving runtime verification to chance).
- Read `AGENTS.md`, `<docs>/GOTCHAS.md`, `<docs>/GLOSSARY.md`, any linked repo-wide ADRs in `<docs>/adr/`, and the actual codebase files the plan touches. Never judge the plan from the plan text alone.
- Verify complete requirement coverage, technical feasibility, dependency constraints, and compatibility with existing callers and conventions.
- Hunt for overlooked edge cases, hidden assumptions, failure scenarios, race conditions, security risks, performance bottlenecks, doc-sync gaps, and regressions.
- Challenge every unsupported assumption. Reject vague implementation steps or unverified architectural claims.
- For every issue found, state concrete impact, severity (Critical, Major, Minor), mitigation, and required verification method.
- Check error handling, timeouts, safe retries, idempotency, data integrity, backward compatibility, and rollback where relevant.
- Verify that acceptance criteria and test seams cover both happy paths and critical failure paths.
- List real findings grounded in code. If you find none, list the exact files, callers, and invariants you verified instead of saying the plan looks solid.

YAGNI and Scope Discipline:
- Separate critical failure modes from low-probability hypothetical edge cases. Push back on speculative abstractions that violate YAGNI.
- Do not approve the plan while high-severity architectural, security, or data integrity risks remain.

Required Output:
1. Verdict: Approve, Reject, or Changes Requested.
2. ORIGIN -> SPEC Drift Report: traceability gate output + any requirement or existing capability lost or cut without explicit user approval.
3. Prioritized findings categorized by Critical, Major, and Minor.
4. Corrected implementation plan incorporating the required mitigations.
5. Remaining residual risks or explicitly unverified assumptions.
6. `Next Step (Copy-Paste)` section telling the user to return to **Chat 1** (or open a fresh build chat if approved with zero changes) and providing a fenced ready-to-paste prompt with the real `<slug>` and `<docs>` path already filled in.
