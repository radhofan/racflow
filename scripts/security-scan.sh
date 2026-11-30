#!/usr/bin/env bash
# Wrapper delegating to the canonical repo-local security-sast-fix skill script.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec bash "$REPO_ROOT/.agents/skills/security-sast-fix/scripts/security-scan.sh" "$@"
