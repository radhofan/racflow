#!/usr/bin/env bash
# Backwards-compatible wrapper delegating to `bin/racrail install` / `uninstall`.
# Registers racrail at user scope with ZERO files added inside any target repository.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec "$REPO_ROOT/bin/racrail" install "$@"
