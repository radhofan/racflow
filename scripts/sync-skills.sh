#!/usr/bin/env bash
# Ensures <project>/.claude/skills is a relative symlink to ../.agents/skills
# so Claude Code, Codex, Antigravity, and Gemini CLI share one repo-local skill set.
set -euo pipefail

PROJECT_DIR="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

if [[ ! -d "$PROJECT_DIR/.agents/skills" ]]; then
  echo "error: $PROJECT_DIR/.agents/skills does not exist" >&2
  exit 1
fi

mkdir -p "$PROJECT_DIR/.claude"

TARGET="$PROJECT_DIR/.claude/skills"
if [[ -d "$TARGET" && ! -L "$TARGET" ]]; then
  if [[ -z "$(ls -A "$TARGET")" ]]; then
    rmdir "$TARGET"
  else
    echo "error: $TARGET is a non-empty real directory. Move any custom skills into $PROJECT_DIR/.agents/skills first." >&2
    exit 1
  fi
fi

ln -sfn "../.agents/skills" "$TARGET"
echo "synced   $TARGET -> ../.agents/skills"
