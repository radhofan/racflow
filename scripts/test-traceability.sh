#!/usr/bin/env bash
# Regression test for .agents/skills/case-d/scripts/check-traceability.sh.
# Builds throwaway feature folders in a temp dir: one valid feature that must PASS,
# and one mutation per failure mode (including the Kia "silently narrowed spec" case)
# that must FAIL with the expected message.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GATE="$REPO_ROOT/.agents/skills/case-d/scripts/check-traceability.sh"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/racflow-trace.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
ERRORS=0

write_good() {
  local d="$1"
  mkdir -p "$d"
  cat >"$d/ORIGIN.md" <<'MD'
# Feature Origin: Page Builder

## Requirement Ledger

| ID | Requirement | Source |
|---|---|---|
| R1 | Tabs widget | Proposal table, row 1 |
| R2 | Typography controls | Proposal table, row 2 |
| R3 | Keep existing Chart component | Original request |
MD
  cat >"$d/SPEC.md" <<'MD'
# Feature Spec: Page Builder

## Requirement Coverage

| ID | Status | Where / Target | Approval |
|---|---|---|---|
| R1 | In Scope | Required Behavior: tabs | - |
| R2 | Deferred | `page-builder-v2` | Approved: 2026-12-04 "typography can wait" |
| R3 | In Scope | Existing Capability Inventory | - |

## Existing Capability Inventory

| Capability | Status | Approval |
|---|---|---|
| Chart | Carried Over | - |
| Legacy Markdown block | Deprecated | Approved: 2026-12-04 "drop markdown block" |

## Verification Surface

| Criterion | Surface | Command / Harness | Harness Exists |
|---|---|---|---|
| AC1 | unit | `npm test -- tabs` | Yes |
| AC2 | runtime-native | `npm run verify:native -- page-builder` | No (T0) |
MD
  cat >"$d/TASKS.md" <<'MD'
# Feature Tasks: Page Builder

## Ticket Graph

| Ticket | Status | Blocked By | Owned Files (disjoint) | Shared Touchpoints | Covers | Required Proof |
|---|---|---|---|---|---|---|
| T0 | Verified | None | `scripts/verify-native.sh` | - | - | automated |
| T1 | Built | T0 | `src/tabs.ts` | `src/registry.ts` | R1 | runtime |
| T2 | Todo | T1 | `src/chart.ts` | - | R3 | automated |

## T0: Native Verification Harness

- Proof: `npm run verify:native -- smoke` -> 3 passed, 0 failed

## T1: Tabs

- Proof: Pending

## T2: Chart Carry-Over

- Proof: Pending
MD
}

expect() {
  local name="$1" want="$2" pattern="$3"; shift 3
  local out code=0
  out="$(bash "$GATE" "$@" 2>&1)" || code=$?
  if [[ "$want" == pass && "$code" -eq 0 ]] || [[ "$want" == fail && "$code" -eq 1 && "$out" == *"$pattern"* ]]; then
    printf 'PASS: %s\n' "$name"
  else
    printf 'FAIL: %s (exit %s)\n%s\n' "$name" "$code" "$out" >&2
    ERRORS=$((ERRORS + 1))
  fi
}

case_dir() { local d="$WORK/$1"; write_good "$d"; printf '%s' "$d"; }

d="$(case_dir good)"
expect "valid feature passes spec stage" pass "" "$d" --stage spec
expect "valid feature passes tasks stage" pass "" "$d"

d="$(case_dir silent-drop)"
sed -i '/^| R2 | Deferred/d' "$d/SPEC.md"
expect "requirement missing from SPEC is blocked (Kia regression)" fail "R2 from ORIGIN.md is missing" "$d" --stage spec

d="$(case_dir unapproved-cut)"
sed -i 's/Approved: 2026-12-04 "typography can wait"/-/' "$d/SPEC.md"
expect "Deferred without approval is blocked" fail "R2 is Deferred without explicit user approval" "$d" --stage spec

d="$(case_dir unapproved-deprecation)"
sed -i 's/Approved: 2026-12-04 "drop markdown block"/-/' "$d/SPEC.md"
expect "deprecated capability without approval is blocked" fail "capability 'Legacy Markdown block' is Deprecated" "$d" --stage spec

d="$(case_dir no-harness)"
sed -i 's/| No (T0) |/| No |/' "$d/SPEC.md"
expect "runtime criterion without harness ticket is blocked" fail "no harness and no harness ticket" "$d" --stage spec

d="$(case_dir unknown-id)"
sed -i 's/^| R3 | In Scope/| R9 | In Scope/' "$d/SPEC.md"
expect "coverage ID not in ledger is blocked" fail "R9, which is not in the ORIGIN.md ledger" "$d" --stage spec

d="$(case_dir uncovered)"
sed -i 's/| R3 | automated |/| - | automated |/' "$d/TASKS.md"
expect "In Scope requirement with no ticket is blocked" fail "R3 is In Scope but no ticket covers it" "$d"

d="$(case_dir fake-verified)"
sed -i 's/^| T1 | Built |/| T1 | Verified |/' "$d/TASKS.md"
expect "Verified without literal proof is blocked" fail "T1 is Verified but its" "$d"

d="$(case_dir blocked-no-owner)"
sed -i 's/^| T2 | Todo |/| T2 | Blocked |/' "$d/TASKS.md"
expect "Blocked without unblock ticket is blocked" fail "T2 is Blocked without an owning unblock ticket" "$d"

d="$(case_dir audit-unverified)"
expect "audit stage rejects unverified tickets" fail "audit: T1 is 'Built', not Verified" "$d" --stage audit

d="$(case_dir audit-ok)"
sed -i -e 's/^| T1 | Built |/| T1 | Verified |/' -e 's/^| T2 | Todo |/| T2 | Verified |/' \
  -e 's/^- Proof: Pending/- Proof: `npm test` -> 12 passed/' "$d/TASKS.md"
expect "fully verified feature passes audit stage" pass "" "$d" --stage audit

if [[ "$ERRORS" -gt 0 ]]; then
  printf '\nTraceability gate tests failed: %d\n' "$ERRORS" >&2
  exit 1
fi
printf '\nAll traceability gate tests passed.\n'
