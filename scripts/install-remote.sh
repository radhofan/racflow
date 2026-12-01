#!/usr/bin/env bash
# Opt-in machine-level installer for using radhofan-ai-coding-workflow remotely /
# zero-touch on coworker or third-party repositories without modifying those repos.
# Never runs automatically during init-project.sh; only runs when explicitly invoked.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/install-remote.sh [options]

Registers radhofan-ai-coding-workflow at user scope so you can use all skills and
rules on coworker repos with ZERO files added inside the target repository.

Options:
  --antigravity     Register skills in ~/.gemini/config/skills.json (Workspace > Global)
  --claude          Install a `claude-rw` launcher script in ~/.local/bin/ using --plugin-dir + --add-dir
  --agents-global   Symlink .agents/skills/* into ~/.agents/skills/ (for Codex, Gemini CLI, Cursor)
  --all             Enable --antigravity, --claude, and --agents-global
  --uninstall       Remove previously installed remote registrations for this workflow repo
  --dry-run         Print planned operations without modifying the filesystem
  -h, --help        Show this help message
EOF
}

DO_ANTIGRAVITY=0
DO_CLAUDE=0
DO_AGENTS_GLOBAL=0
UNINSTALL=0
DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --antigravity) DO_ANTIGRAVITY=1; shift ;;
    --claude) DO_CLAUDE=1; shift ;;
    --agents-global) DO_AGENTS_GLOBAL=1; shift ;;
    --all) DO_ANTIGRAVITY=1; DO_CLAUDE=1; DO_AGENTS_GLOBAL=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ "$DO_ANTIGRAVITY" -eq 0 && "$DO_CLAUDE" -eq 0 && "$DO_AGENTS_GLOBAL" -eq 0 ]]; then
  echo "error: specify at least one target (--antigravity, --claude, --agents-global, or --all)" >&2
  usage >&2
  exit 2
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_SRC="$REPO_ROOT/.agents/skills"
PLUGIN_SRC="$REPO_ROOT/.agents/plugin"
SCRATCH_ROOT="$HOME/.local/share/radhofan-workflow/workspaces"

if [[ "$DRY_RUN" -eq 0 && "$UNINSTALL" -eq 0 ]]; then
  mkdir -p "$SCRATCH_ROOT"
fi

# 1. Antigravity (~/.gemini/config/skills.json)
if [[ "$DO_ANTIGRAVITY" -eq 1 ]]; then
  AGY_SKILLS_JSON="$HOME/.gemini/config/skills.json"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    if [[ "$UNINSTALL" -eq 1 ]]; then
      echo "dry-run  remove $SKILLS_SRC from $AGY_SKILLS_JSON"
    else
      echo "dry-run  add $SKILLS_SRC to $AGY_SKILLS_JSON"
    fi
  else
    python3 - "$AGY_SKILLS_JSON" "$SKILLS_SRC" "$UNINSTALL" <<'PY'
import json, pathlib, sys

cfg_path = pathlib.Path(sys.argv[1])
skills_src = sys.argv[2]
uninstall = sys.argv[3] == "1"

cfg_path.parent.mkdir(parents=True, exist_ok=True)
if cfg_path.exists():
    data = json.loads(cfg_path.read_text(encoding="utf-8"))
else:
    data = {}

entries = data.get("entries")
if not isinstance(entries, list):
    entries = []

entries = [e for e in entries if not (isinstance(e, dict) and e.get("path") == skills_src)]
if not uninstall:
    entries.append({"path": skills_src})

data["entries"] = entries
cfg_path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
action = "removed" if uninstall else "registered"
print(f"{action:8s} {skills_src} in {cfg_path}")
PY
  fi
fi

# 2. Claude Code launcher (~/.local/bin/claude-rw)
if [[ "$DO_CLAUDE" -eq 1 ]]; then
  LAUNCHER="$HOME/.local/bin/claude-rw"
  if [[ "$UNINSTALL" -eq 1 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "dry-run  rm -f $LAUNCHER"
    else
      rm -f "$LAUNCHER"
      echo "removed  $LAUNCHER"
    fi
  else
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "dry-run  write executable launcher $LAUNCHER -> claude --plugin-dir $PLUGIN_SRC --add-dir $REPO_ROOT"
    else
      mkdir -p "$(dirname "$LAUNCHER")"
      cat > "$LAUNCHER" <<EOF
#!/usr/bin/env bash
# Launches Claude Code with radhofan-ai-coding-workflow mounted externally (zero files in target repo).
set -euo pipefail
export CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1
export RADHOFAN_WORKFLOW_SCRATCH_ROOT="$SCRATCH_ROOT"
exec claude \\
  --plugin-dir "$PLUGIN_SRC" \\
  --add-dir "$REPO_ROOT" \\
  "\$@"
EOF
      chmod +x "$LAUNCHER"
      echo "wrote    $LAUNCHER (ensure ~/.local/bin is in your PATH)"
    fi
  fi
fi

# 3. Cross-harness global skills (~/.agents/skills/ symlinks for Codex, Gemini CLI, Cursor)
if [[ "$DO_AGENTS_GLOBAL" -eq 1 ]]; then
  GLOBAL_SKILLS="$HOME/.agents/skills"
  if [[ "$UNINSTALL" -eq 1 ]]; then
    if [[ -d "$GLOBAL_SKILLS" ]]; then
      for link in "$GLOBAL_SKILLS"/*; do
        [[ -L "$link" ]] || continue
        target="$(readlink "$link")"
        if [[ "$target" == "$SKILLS_SRC/"* ]]; then
          if [[ "$DRY_RUN" -eq 1 ]]; then
            echo "dry-run  rm $link"
          else
            rm "$link"
            echo "removed  $link"
          fi
        fi
      done
    fi
  else
    if [[ "$DRY_RUN" -eq 0 ]]; then
      mkdir -p "$GLOBAL_SKILLS"
    fi
    linked=0
    for skill_dir in "$SKILLS_SRC"/*; do
      [[ -d "$skill_dir" ]] || continue
      name="$(basename "$skill_dir")"
      dst="$GLOBAL_SKILLS/$name"
      if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "dry-link $dst -> $skill_dir"
      else
        if [[ -L "$dst" || ! -e "$dst" ]]; then
          ln -sfn "$skill_dir" "$dst"
          linked=$((linked + 1))
        else
          echo "skip     $dst (non-symlink already exists)"
        fi
      fi
    done
    if [[ "$DRY_RUN" -eq 0 ]]; then
      echo "linked   $linked skill(s) into $GLOBAL_SKILLS"
    fi
  fi
fi

if [[ "$DRY_RUN" -eq 0 && "$UNINSTALL" -eq 0 ]]; then
  echo "Scratch workspace for coworker-repo specs/plans: $SCRATCH_ROOT/<repo-name>/features/<slug>/"
fi
