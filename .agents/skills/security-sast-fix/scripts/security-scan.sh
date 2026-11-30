#!/usr/bin/env bash
# Runs Semgrep and CodeQL security scans against a target directory without
# writing build artifacts or databases inside the repository (CodeQL DBs use /tmp).
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: security-scan.sh [options] [target-dir]

Options:
  --tool <mode>    both (default) | semgrep | codeql
  --lang <lang>    CodeQL language override (e.g. javascript-typescript, python, go, java-kotlin)
  --strict         Exit non-zero if a requested scanner is missing (default reports BLOCKED)
  -h, --help       Show this help message
EOF
}

TOOL="both"
LANG_OVERRIDE=""
STRICT=0
TARGET="."

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tool)
      TOOL="${2:-}"
      shift 2
      ;;
    --lang)
      LANG_OVERRIDE="${2:-}"
      shift 2
      ;;
    --strict)
      STRICT=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      TARGET="$1"
      shift
      ;;
  esac
done

TARGET="$(cd "$TARGET" && pwd)"
FINDINGS=0
BLOCKED=0

detect_codeql_langs() {
  local dir="$1"
  local langs=()
  if [[ -n "$LANG_OVERRIDE" ]]; then
    echo "$LANG_OVERRIDE"
    return 0
  fi
  if find "$dir" -maxdepth 4 \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' \) \
    -not -path '*/node_modules/*' -not -path '*/.next/*' -not -path '*/dist/*' -not -path '*/.agents/*' -not -path '*/.claude/*' \
    -print -quit | grep -q .; then
    langs+=("javascript-typescript")
  fi
  if find "$dir" -maxdepth 4 -name '*.py' \
    -not -path '*/.venv/*' -not -path '*/venv/*' -not -path '*/__pycache__/*' -not -path '*/.agents/*' -not -path '*/.claude/*' \
    -print -quit | grep -q .; then
    langs+=("python")
  fi
  if find "$dir" -maxdepth 4 -name '*.go' -not -path '*/vendor/*' -print -quit | grep -q .; then
    langs+=("go")
  fi
  if find "$dir" -maxdepth 4 \( -name '*.java' -o -name '*.kt' \) -not -path '*/build/*' -not -path '*/android/build/*' -print -quit | grep -q .; then
    langs+=("java-kotlin")
  fi
  printf '%s\n' "${langs[@]}"
}

run_semgrep() {
  echo "=== SEMGREP ($TARGET) ==="
  if ! command -v semgrep >/dev/null 2>&1; then
    echo "BLOCKED: semgrep is not installed. Install with: pipx install semgrep (or pip install semgrep)"
    BLOCKED=$((BLOCKED + 1))
    return 0
  fi
  if ! semgrep scan \
    --config auto \
    --severity ERROR \
    --severity WARNING \
    --exclude '.agents' \
    --exclude '.claude' \
    --exclude '.codegraph' \
    --exclude 'deprecated' \
    --exclude 'node_modules' \
    --exclude '.next' \
    --exclude 'dist' \
    --exclude 'build' \
    --exclude '.venv' \
    --exclude 'venv' \
    --error \
    "$TARGET"; then
    FINDINGS=$((FINDINGS + 1))
  else
    echo "PASS: semgrep found no ERROR/WARNING issues"
  fi
}

codeql_suite_for_lang() {
  case "$1" in
    javascript-typescript|javascript) echo "codeql/javascript-queries:codeql-suites/javascript-security-extended.qls" ;;
    python) echo "codeql/python-queries:codeql-suites/python-security-extended.qls" ;;
    go) echo "codeql/go-queries:codeql-suites/go-security-extended.qls" ;;
    java-kotlin|java) echo "codeql/java-queries:codeql-suites/java-security-extended.qls" ;;
    cpp|c-cpp) echo "codeql/cpp-queries:codeql-suites/cpp-security-extended.qls" ;;
    csharp) echo "codeql/csharp-queries:codeql-suites/csharp-security-extended.qls" ;;
    ruby) echo "codeql/ruby-queries:codeql-suites/ruby-security-extended.qls" ;;
    rust) echo "codeql/rust-queries:codeql-suites/rust-security-extended.qls" ;;
    swift) echo "codeql/swift-queries:codeql-suites/swift-security-extended.qls" ;;
    *) echo "" ;;
  esac
}

run_codeql() {
  echo "=== CODEQL ($TARGET) ==="
  if ! command -v codeql >/dev/null 2>&1; then
    echo "BLOCKED: codeql CLI is not installed. Download codeql-bundle from https://github.com/github/codeql-action/releases and add it to PATH."
    BLOCKED=$((BLOCKED + 1))
    return 0
  fi

  mapfile -t langs < <(detect_codeql_langs "$TARGET")
  if [[ "${#langs[@]}" -eq 0 ]]; then
    echo "INFO: no CodeQL-supported source language detected in $TARGET (e.g. Dart/Flutter is not supported by CodeQL; rely on Semgrep + security-audit)."
    return 0
  fi

  local tmp_root
  tmp_root="$(mktemp -d)"
  trap 'rm -rf "$tmp_root"' RETURN

  for lang in "${langs[@]}"; do
    [[ -z "$lang" ]] && continue
    local suite
    suite="$(codeql_suite_for_lang "$lang")"
    if [[ -z "$suite" ]]; then
      echo "BLOCKED: no CodeQL security suite mapping for language '$lang'"
      BLOCKED=$((BLOCKED + 1))
      continue
    fi
    local db_dir="$tmp_root/db-$lang"
    local sarif="$tmp_root/results-$lang.sarif"
    echo "codeql: scanning language=$lang suite=$suite (ephemeral DB in $db_dir)"
    if ! codeql database create "$db_dir" --language="$lang" --source-root="$TARGET" --overwrite; then
      echo "BLOCKED: codeql database create failed for $lang"
      BLOCKED=$((BLOCKED + 1))
      continue
    fi
    if ! codeql database analyze "$db_dir" \
      "$suite" \
      --format=sarif-latest \
      --output="$sarif"; then
      echo "BLOCKED: codeql database analyze failed for $lang"
      BLOCKED=$((BLOCKED + 1))
      continue
    fi
    python3 - "$sarif" "$lang" <<'PY' || FINDINGS=$((FINDINGS + 1))
import json, sys
sarif = json.load(open(sys.argv[1], encoding="utf-8"))
lang = sys.argv[2]
results = []
for run in sarif.get("runs", []):
    for r in run.get("results", []):
        rule = r.get("ruleId", "unknown")
        level = r.get("level", "warning")
        msg = (r.get("message") or {}).get("text", "").strip()
        locs = r.get("locations") or []
        loc_str = "unknown"
        if locs:
            pl = (locs[0].get("physicalLocation") or {})
            uri = (pl.get("artifactLocation") or {}).get("uri", "unknown")
            line = (pl.get("region") or {}).get("startLine", "?")
            loc_str = f"{uri}:{line}"
        results.append((level, rule, loc_str, msg))
if not results:
    print(f"PASS: codeql ({lang}) found 0 alerts")
    sys.exit(0)
print(f"FAIL: codeql ({lang}) found {len(results)} alert(s):")
for level, rule, loc_str, msg in results:
    print(f"  [{level}] {rule} at {loc_str} — {msg}")
sys.exit(1)
PY
  done
}

case "$TOOL" in
  both)
    run_semgrep
    run_codeql
    ;;
  semgrep)
    run_semgrep
    ;;
  codeql)
    run_codeql
    ;;
  *)
    echo "error: --tool must be one of: both, semgrep, codeql" >&2
    exit 2
    ;;
esac

if [[ "$FINDINGS" -gt 0 ]]; then
  echo "Security scan reported findings ($FINDINGS scanner(s)). Fix confirmed vulnerabilities and re-scan." >&2
  exit 1
fi

if [[ "$STRICT" -eq 1 && "$BLOCKED" -gt 0 ]]; then
  echo "Security scan blocked ($BLOCKED unavailable scanner(s)) in --strict mode." >&2
  exit 2
fi

exit 0
