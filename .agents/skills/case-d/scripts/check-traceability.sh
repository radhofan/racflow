#!/usr/bin/env bash
# Case D traceability gate: proves that nothing promised in ORIGIN.md was silently
# dropped from SPEC.md / TASKS.md, and that ticket statuses carry real proof.
#
# Usage: check-traceability.sh <features/<slug> dir> [--stage spec|tasks|audit]
#   spec   ORIGIN ledger -> SPEC coverage, capability inventory, verification surface
#   tasks  spec checks + every In Scope R maps to a ticket, ticket statuses are valid
#   audit  tasks checks + every ticket is Verified with recorded proof
# Default stage: tasks if TASKS.md exists, otherwise spec.
# Exit 0 = PASS (handoff allowed). Exit 1 = FAIL (handoff blocked). Exit 2 = usage error.
set -euo pipefail

usage() {
  sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

[[ $# -ge 1 ]] || usage
DIR="${1%/}"
shift
STAGE=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --stage) STAGE="${2:-}"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "unknown argument: $1" >&2; usage ;;
  esac
done

[[ -d "$DIR" ]] || { echo "error: feature directory not found: $DIR" >&2; exit 2; }
if [[ -z "$STAGE" ]]; then
  if [[ -f "$DIR/TASKS.md" ]]; then STAGE="tasks"; else STAGE="spec"; fi
fi
case "$STAGE" in spec|tasks|audit) ;; *) echo "error: invalid --stage '$STAGE'" >&2; exit 2 ;; esac

ORIGIN="$DIR/ORIGIN.md"
SPEC="$DIR/SPEC.md"
TASKS="$DIR/TASKS.md"
ERRORS=0

fail() { printf 'FAIL: %s\n' "$1" >&2; ERRORS=$((ERRORS + 1)); }
info() { printf 'INFO: %s\n' "$1"; }

# Print the data rows of the first markdown table under "## <heading>" as
# tab-separated, trimmed cells (backticks removed). Header + separator rows skipped.
table_rows() {
  local file="$1" heading="$2"
  awk -v want="$heading" '
    BEGIN { insec = 0; row = 0 }
    /^## / {
      h = $0; sub(/^## +/, "", h); sub(/[ \t]+$/, "", h)
      if (insec) exit
      if (h == want) insec = 1
      next
    }
    insec && /^[ \t]*\|/ {
      row++
      if (row <= 2) next
      line = $0
      gsub(/`/, "", line)
      sub(/^[ \t]*\|/, "", line); sub(/\|[ \t]*$/, "", line)
      n = split(line, c, "|")
      out = ""
      for (i = 1; i <= n; i++) {
        v = c[i]; gsub(/^[ \t]+|[ \t]+$/, "", v)
        out = out (i > 1 ? "\t" : "") v
      }
      print out
      next
    }
    insec && row > 0 && !/^[ \t]*\|/ && NF > 0 { exit }
  ' "$file"
}

has_heading() { grep -Eq "^## +$2[[:space:]]*$" "$1"; }
is_approved() { [[ "$1" =~ [Aa]pproved:[[:space:]]*[^[:space:]] ]]; }

# ---------- Stage: spec ----------
for f in "$ORIGIN" "$SPEC"; do
  [[ -f "$f" ]] || fail "missing $(basename "$f") in $DIR"
done
if [[ "$ERRORS" -gt 0 ]]; then
  printf '\nTraceability gate BLOCKED (%d error(s)). Do not hand off.\n' "$ERRORS" >&2
  exit 1
fi

has_heading "$ORIGIN" "Requirement Ledger" || fail "ORIGIN.md has no '## Requirement Ledger' section"
has_heading "$SPEC" "Requirement Coverage" || fail "SPEC.md has no '## Requirement Coverage' section"
has_heading "$SPEC" "Existing Capability Inventory" || fail "SPEC.md has no '## Existing Capability Inventory' section"
has_heading "$SPEC" "Verification Surface" || fail "SPEC.md has no '## Verification Surface' section"

declare -A LEDGER=() COVER_STATUS=()
while IFS=$'\t' read -r id _rest; do
  [[ "$id" =~ ^R[0-9]+$ ]] || { [[ -n "$id" ]] && fail "ORIGIN.md ledger row has invalid ID '$id' (expected R1, R2, ...)"; continue; }
  [[ -z "${LEDGER[$id]:-}" ]] || fail "ORIGIN.md ledger has duplicate ID $id"
  LEDGER[$id]=1
done < <(table_rows "$ORIGIN" "Requirement Ledger")
[[ "${#LEDGER[@]}" -gt 0 ]] || fail "ORIGIN.md Requirement Ledger is empty (extract every promised item as R1..Rn)"

in_scope=0 deferred=0 dropped=0
while IFS=$'\t' read -r id status where approval _rest; do
  [[ -n "$id" ]] || continue
  if [[ -z "${LEDGER[$id]:-}" ]]; then
    fail "SPEC.md coverage lists $id, which is not in the ORIGIN.md ledger"
    continue
  fi
  COVER_STATUS[$id]="$status"
  case "$status" in
    "In Scope")
      in_scope=$((in_scope + 1))
      [[ -n "$where" && "$where" != "-" && "$where" != "—" ]] || fail "$id is In Scope but names no SPEC section"
      ;;
    Deferred|Dropped)
      [[ "$status" == Deferred ]] && deferred=$((deferred + 1)) || dropped=$((dropped + 1))
      is_approved "$approval" || fail "$id is $status without explicit user approval ('Approved: <date> <quote>') - silent scope cut"
      ;;
    *) fail "$id has invalid coverage status '$status' (use In Scope, Deferred, or Dropped)" ;;
  esac
done < <(table_rows "$SPEC" "Requirement Coverage")

for id in "${!LEDGER[@]}"; do
  [[ -n "${COVER_STATUS[$id]:-}" ]] || fail "$id from ORIGIN.md is missing from SPEC.md Requirement Coverage - silently dropped"
done

while IFS=$'\t' read -r cap status approval _rest; do
  [[ -n "$cap" ]] || continue
  case "$status" in
    "Carried Over"|"N/A") ;;
    Deprecated) is_approved "$approval" || fail "capability '$cap' is Deprecated without explicit user approval" ;;
    *) fail "capability '$cap' has invalid status '$status' (use Carried Over, Deprecated, or N/A)" ;;
  esac
done < <(table_rows "$SPEC" "Existing Capability Inventory")

while IFS=$'\t' read -r crit surface cmd exists _rest; do
  [[ -n "$crit" ]] || continue
  case "$surface" in
    unit|integration|runtime-web|runtime-native|manual) ;;
    *) fail "verification row '$crit' has invalid surface '$surface' (unit, integration, runtime-web, runtime-native, manual)" ;;
  esac
  [[ -n "$cmd" && "$cmd" != "-" && "$cmd" != "—" ]] || fail "verification row '$crit' names no command or harness"
  if [[ "$exists" =~ ^[Nn]o ]] && ! [[ "$exists $cmd" =~ T[0-9]+ ]]; then
    fail "verification row '$crit' has no harness and no harness ticket (add T0 or reference Tn)"
  fi
  if [[ "$surface" == manual ]] && ! is_approved "$exists $cmd"; then
    fail "verification row '$crit' is manual-only without user approval"
  fi
done < <(table_rows "$SPEC" "Verification Surface")

info "spec: ${#LEDGER[@]} requirements -> $in_scope in scope, $deferred deferred, $dropped dropped"

# ---------- Stage: tasks ----------
if [[ "$STAGE" == tasks || "$STAGE" == audit ]]; then
  if [[ ! -f "$TASKS" ]]; then
    fail "missing TASKS.md in $DIR"
  else
    has_heading "$TASKS" "Ticket Graph" || fail "TASKS.md has no '## Ticket Graph' section"
    declare -A COVERED=() TICKET_STATUS=()
    tickets=0 verified=0 built=0 todo=0 blocked=0
    while IFS=$'\t' read -r tid status _blk _owned _shared covers proof _rest; do
      [[ -n "$tid" ]] || continue
      [[ "$tid" =~ ^T[0-9]+$ ]] || { fail "TASKS.md ticket row has invalid ID '$tid'"; continue; }
      tickets=$((tickets + 1))
      TICKET_STATUS[$tid]="$status"
      case "$status" in
        Todo) todo=$((todo + 1)) ;;
        Built) built=$((built + 1)) ;;
        Verified) verified=$((verified + 1)) ;;
        Blocked*)
          blocked=$((blocked + 1))
          [[ "$status" =~ unblock:[[:space:]]*T[0-9]+ ]] || fail "$tid is Blocked without an owning unblock ticket ('Blocked (unblock: Tn)')"
          ;;
        *) fail "$tid has invalid status '$status' (Todo, Built, Verified, Blocked (unblock: Tn))" ;;
      esac
      case "$proof" in automated|runtime) ;; *) fail "$tid has invalid required proof level '$proof' (automated or runtime)" ;; esac
      for r in $(grep -oE 'R[0-9]+' <<<"$covers" || true); do
        [[ -n "${LEDGER[$r]:-}" ]] || fail "$tid covers $r, which is not in the ORIGIN.md ledger"
        COVERED[$r]=1
      done
      if [[ "$status" == Verified ]]; then
        section="$(awk -v t="$tid" '$0 ~ "^## "t"([: ]|$)" {f=1; next} /^## / {f=0} f' "$TASKS")"
        grep -Eq '^- Proof:[[:space:]]*[^[:space:]]' <<<"$section" && ! grep -Eq '^- Proof:[[:space:]]*(Pending|TBD|None)' <<<"$section" \
          || fail "$tid is Verified but its '## $tid' section has no '- Proof:' line with literal evidence"
      fi
    done < <(table_rows "$TASKS" "Ticket Graph")
    [[ "$tickets" -gt 0 ]] || fail "TASKS.md Ticket Graph is empty"

    for id in "${!COVER_STATUS[@]}"; do
      if [[ "${COVER_STATUS[$id]}" == "In Scope" && -z "${COVERED[$id]:-}" ]]; then
        fail "$id is In Scope but no ticket covers it - it would be silently dropped at build time"
      fi
    done
    info "tasks: $tickets tickets -> Progress: $verified verified / $built built / $todo todo / $blocked blocked"

    if [[ "$STAGE" == audit ]]; then
      for tid in "${!TICKET_STATUS[@]}"; do
        [[ "${TICKET_STATUS[$tid]}" == Verified ]] || fail "audit: $tid is '${TICKET_STATUS[$tid]}', not Verified"
      done
    fi
  fi
fi

if [[ "$ERRORS" -gt 0 ]]; then
  printf '\nTraceability gate BLOCKED (%d error(s)). Fix the docs or get explicit user approval; do not hand off.\n' "$ERRORS" >&2
  exit 1
fi
printf '\nTraceability gate PASSED (stage: %s).\n' "$STAGE"
