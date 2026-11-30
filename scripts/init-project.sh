#!/usr/bin/env bash
# Stamps radhofan-ai-coding-workflow into a target project directory.
# Never runs git commands. Never touches global agent directories.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/init-project.sh [options] <target-dir>

Options:
  --preset <name>    Append a stack preset to AGENTS.md:
                     flutter-mvvm | nextjs-shadcn | python-kedro-ml | react-vite-ts
  --bundle <mode>    Which skills to copy into .agents/skills/ (default: all):
                     all  = all 59 skills (Matt Pocock + Superpowers + Security + UI/UX + Titstack + Radhofan)
                     core = core daily workflow skills only (31 skills)
                     none = do not copy skills
  --with-prompts     Also copy prompts/ into <target-dir>/docs/prompts/
  --upgrade-defaults Append or refresh ONLY the Universal Workflow Defaults block
                     (<!-- BEGIN:radhofan-workflow-defaults --> ... <!-- END:radhofan-workflow-defaults -->)
                     in an existing <target-dir>/AGENTS.md without touching project-specific rules
  --docs-dir <rel>   Relative docs directory inside target (default: docs; use docs/docs for Kedro)
  --skip-codegraph   Skip automatic CodeGraph CLI check and .codegraph/ init/sync
  --force            Overwrite existing template files (default skips existing files)
  --dry-run          Print planned operations without modifying the filesystem
  -h, --help         Show this help message
EOF
}

PRESET=""
BUNDLE="all"
WITH_PROMPTS=0
UPGRADE_DEFAULTS=0
DOCS_DIR="docs"
SKIP_CODEGRAPH=0
FORCE=0
DRY_RUN=0
TARGET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --preset)
      PRESET="${2:-}"
      shift 2
      ;;
    --bundle)
      BUNDLE="${2:-}"
      shift 2
      ;;
    --with-prompts)
      WITH_PROMPTS=1
      shift
      ;;
    --upgrade-defaults)
      UPGRADE_DEFAULTS=1
      shift
      ;;
    --docs-dir)
      DOCS_DIR="${2:-}"
      shift 2
      ;;
    --skip-codegraph)
      SKIP_CODEGRAPH=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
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
      if [[ -n "$TARGET" ]]; then
        echo "error: multiple target directories supplied" >&2
        exit 2
      fi
      TARGET="$1"
      shift
      ;;
  esac
done

if [[ -z "$TARGET" ]]; then
  echo "error: target directory is required" >&2
  usage >&2
  exit 2
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -n "$PRESET" && ! -f "$REPO_ROOT/presets/$PRESET.md" ]]; then
  echo "error: unknown preset '$PRESET'. Available:" >&2
  ls -1 "$REPO_ROOT/presets" | sed 's/\.md$//' >&2
  exit 2
fi

if [[ "$BUNDLE" != "all" && "$BUNDLE" != "core" && "$BUNDLE" != "none" ]]; then
  echo "error: --bundle must be one of: all, core, none" >&2
  exit 2
fi

CORE_SKILLS=(
  ai-project-manager
  ask-matt
  brainstorming
  code-review
  codebase-design
  diagnosing-bugs
  domain-modeling
  grill-me
  grill-with-docs
  grilling
  handoff
  im-lost
  impeccable
  implement
  improve-codebase-architecture
  markdown-rules
  pr-readiness
  production-readiness-review
  retro
  security-audit
  security-sast-fix
  systematic-debugging
  tdd
  test-driven-development
  to-spec
  to-tickets
  ui-ux-pro-max
  using-superpowers
  verification-before-completion
  wayfinder
  writing-plans
)

copy_file() {
  local src="$1"
  local dst="$2"
  if [[ -e "$dst" && "$FORCE" -ne 1 ]]; then
    echo "skip     $dst (already exists)"
    return 0
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "dry-copy $src -> $dst"
    return 0
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  echo "wrote    $dst"
}

copy_dir() {
  local src="$1"
  local dst="$2"
  if [[ -e "$dst" && "$FORCE" -ne 1 ]]; then
    echo "skip     $dst (already exists)"
    return 0
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "dry-dir  $src -> $dst"
    return 0
  fi
  rm -rf "$dst"
  mkdir -p "$(dirname "$dst")"
  cp -R "$src" "$dst"
  echo "copied   $dst"
}

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "dry-run: target=$TARGET bundle=$BUNDLE preset=${PRESET:-none}"
else
  mkdir -p "$TARGET"
fi

# 1. Copy starter template files (remapping docs/ to $DOCS_DIR if customized)
# When --upgrade-defaults is set, also refresh non-project-specific template assets
# (WORKFLOW.md, features/README.md, features/_template/*) without touching user docs.
while IFS= read -r -d '' file; do
  rel="${file#"$REPO_ROOT/template/"}"
  is_managed_doc=0
  case "$rel" in
    docs/WORKFLOW.md|docs/README_GUIDE.md|docs/features/README.md|docs/features/_template/*)
      is_managed_doc=1
      ;;
  esac
  if [[ "$rel" == docs/* && "$DOCS_DIR" != "docs" ]]; then
    rel="$DOCS_DIR/${rel#docs/}"
  fi
  if [[ "$UPGRADE_DEFAULTS" -eq 1 && "$is_managed_doc" -eq 1 ]]; then
    prev_force="$FORCE"
    FORCE=1
    copy_file "$file" "$TARGET/$rel"
    FORCE="$prev_force"
  else
    copy_file "$file" "$TARGET/$rel"
  fi
done < <(find "$REPO_ROOT/template" -type f -print0 | sort -z)

# 1b. Optionally upgrade ONLY the Universal Workflow Defaults block in existing AGENTS.md
if [[ "$UPGRADE_DEFAULTS" -eq 1 && -f "$TARGET/AGENTS.md" ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "dry-upgrade-defaults $TARGET/AGENTS.md"
  else
    python3 - "$REPO_ROOT/template/AGENTS.md" "$TARGET/AGENTS.md" <<'PY'
import pathlib, re, sys

template_text = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
target_path = pathlib.Path(sys.argv[2])
target_text = target_path.read_text(encoding="utf-8")

begin = "<!-- BEGIN:radhofan-workflow-defaults -->"
end = "<!-- END:radhofan-workflow-defaults -->"

m_tpl = re.search(re.escape(begin) + r".*?" + re.escape(end), template_text, flags=re.S)
if not m_tpl:
    print("error: defaults block missing in template/AGENTS.md", file=sys.stderr)
    sys.exit(1)
defaults_block = m_tpl.group(0)

if begin in target_text and end in target_text:
    updated = re.sub(
        re.escape(begin) + r".*?" + re.escape(end),
        lambda _: defaults_block,
        target_text,
        count=1,
        flags=re.S,
    )
    action = "updated"
elif "<!-- BEGIN:nextjs-agent-rules -->" in target_text:
    updated = target_text.replace(
        "<!-- BEGIN:nextjs-agent-rules -->",
        defaults_block + "\n\n<!-- BEGIN:nextjs-agent-rules -->",
        1,
    )
    action = "inserted"
else:
    updated = target_text.rstrip() + "\n\n" + defaults_block + "\n"
    action = "appended"

target_path.write_text(updated, encoding="utf-8")
print(f"{action}  workflow defaults block in {target_path}")
PY
  fi
fi

# 2. Optionally append stack preset into target AGENTS.md (inside project-specific section)
if [[ -n "$PRESET" ]]; then
  preset_file="$REPO_ROOT/presets/$PRESET.md"
  target_agents="$TARGET/AGENTS.md"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "dry-append $preset_file -> $target_agents"
  else
    if ! grep -q "Stack Preset:" "$target_agents" 2>/dev/null; then
      python3 - "$preset_file" "$target_agents" <<'PY'
import pathlib, sys
preset_lines = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8").splitlines()[2:]
preset_body = "\n".join(preset_lines).strip()
target_path = pathlib.Path(sys.argv[2])
text = target_path.read_text(encoding="utf-8")
marker = "<!-- END:project-specific-rules -->"
if marker in text:
    text = text.replace(marker, preset_body + "\n" + marker, 1)
else:
    text = text.rstrip() + "\n\n" + preset_body + "\n"
target_path.write_text(text, encoding="utf-8")
PY
      echo "appended preset '$PRESET' -> $target_agents"
    else
      echo "skip     preset append (AGENTS.md already contains a preset)"
    fi
  fi
fi

# 3. Copy selected skills into <target>/.agents/skills/
# When --upgrade-defaults is set, refresh workflow-managed custom/security/UI skills
# while skipping unrelated project-specific skills.
copy_skill() {
  local src="$1"
  local name="$2"
  local dst="$TARGET/.agents/skills/$name"
  if [[ "$UPGRADE_DEFAULTS" -eq 1 ]]; then
    case "$name" in
      im-lost|production-readiness-review|pr-readiness|markdown-rules|security-sast-fix|security-audit|ui-ux-pro-max|impeccable)
        local prev_force="$FORCE"
        FORCE=1
        copy_dir "$src" "$dst"
        FORCE="$prev_force"
        return 0
        ;;
    esac
  fi
  copy_dir "$src" "$dst"
}

if [[ "$BUNDLE" == "all" ]]; then
  for skill_dir in "$REPO_ROOT/.agents/skills"/*; do
    [[ -d "$skill_dir" ]] || continue
    name="$(basename "$skill_dir")"
    copy_skill "$skill_dir" "$name"
  done
elif [[ "$BUNDLE" == "core" ]]; then
  for name in "${CORE_SKILLS[@]}"; do
    skill_dir="$REPO_ROOT/.agents/skills/$name"
    [[ -d "$skill_dir" ]] || continue
    copy_skill "$skill_dir" "$name"
  done
fi

# 4. Sync .claude/skills -> ../.agents/skills symlink
if [[ "$BUNDLE" != "none" ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "dry-link $TARGET/.claude/skills -> ../.agents/skills"
  else
    "$REPO_ROOT/scripts/sync-skills.sh" "$TARGET"
  fi
fi

# 5. Optionally copy prompts/ into <docs-dir>/prompts/ (refresh when --upgrade-defaults is set)
if [[ "$WITH_PROMPTS" -eq 1 ]]; then
  for pf in "$REPO_ROOT/prompts"/*; do
    [[ -f "$pf" ]] || continue
    if [[ "$UPGRADE_DEFAULTS" -eq 1 ]]; then
      prev_force="$FORCE"
      FORCE=1
      copy_file "$pf" "$TARGET/$DOCS_DIR/prompts/$(basename "$pf")"
      FORCE="$prev_force"
    else
      copy_file "$pf" "$TARGET/$DOCS_DIR/prompts/$(basename "$pf")"
    fi
  done
fi

# 6. Always ensure CodeGraph (@colbymchenry/codegraph) is installed and indexed (local-only)
if [[ "$SKIP_CODEGRAPH" -eq 0 ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    if ! command -v codegraph >/dev/null 2>&1; then
      echo "dry-run  npm install -g @colbymchenry/codegraph"
    fi
    if [[ -d "$TARGET/.codegraph" ]]; then
      echo "dry-run  codegraph sync $TARGET"
    else
      echo "dry-run  codegraph init --yes --local-only $TARGET"
    fi
  else
    if ! command -v codegraph >/dev/null 2>&1; then
      if command -v npm >/dev/null 2>&1; then
        echo "install  @colbymchenry/codegraph"
        npm install -g @colbymchenry/codegraph
      else
        echo "warn     codegraph CLI not found and npm is unavailable; install manually: npm install -g @colbymchenry/codegraph" >&2
      fi
    fi
    if command -v codegraph >/dev/null 2>&1; then
      if [[ -d "$TARGET/.codegraph" ]]; then
        echo "codegraph sync -> $TARGET"
        codegraph sync "$TARGET"
      else
        echo "codegraph init --yes --local-only -> $TARGET"
        codegraph init --yes --local-only "$TARGET"
      fi
    fi
  fi
fi

echo "Done. Review $TARGET/AGENTS.md and $TARGET/README.md to fill in project specifics."
