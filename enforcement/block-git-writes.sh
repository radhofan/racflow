#!/usr/bin/env bash
# PreToolUse hook for Claude Code (or any compatible harness).
# Allows read-only git inspection (status, diff, log, show, branch --show-current, rev-parse)
# and blocks ALL git write, history-changing, or restore commands (NEVER RESTORE).
set -euo pipefail

INPUT="$(cat)"
if command -v jq >/dev/null 2>&1; then
  COMMAND="$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty')"
elif command -v python3 >/dev/null 2>&1; then
  COMMAND="$(printf '%s' "$INPUT" | python3 -c 'import json,sys; d=json.load(sys.stdin); print((d.get("tool_input") or {}).get("command", ""))')"
else
  COMMAND="$INPUT"
fi

[ -z "$COMMAND" ] && exit 0

BLOCKED_PATTERNS=(
  '(^|[;&|[:space:]])git[[:space:]]+([^;&|]*[[:space:]])?(add|commit|push|pull|fetch|checkout|restore|reset|stash|clean|merge|rebase|cherry-pick|revert|switch|tag|init|rm|mv|am|apply|bisect|worktree)([[:space:]]|$)'
  '(^|[;&|[:space:]])git[[:space:]]+([^;&|]*[[:space:]])?branch[[:space:]]+([^;&|]*[[:space:]])?(-[dDmMcC]|--delete|--move|--copy)([[:space:]]|$)'
  '(^|[;&|[:space:]])rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f'
  '(^|[;&|[:space:]])rm[[:space:]]+-[a-zA-Z]*f[a-zA-Z]*r'
)

for pattern in "${BLOCKED_PATTERNS[@]}"; do
  if printf '%s\n' "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' is forbidden by Radhofan workflow guardrails (read-only git only, NEVER RESTORE, user handles git)." >&2
    exit 2
  fi
done

exit 0
