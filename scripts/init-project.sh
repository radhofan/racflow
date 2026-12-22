#!/usr/bin/env bash
# Stamps racrail into a target project directory, OR mounts a
# coworker-safe --stealth overlay hidden in .git/info/exclude (zero git status noise).
# Never runs git commands. Never touches global agent directories.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/init-project.sh [options] <target-dir>

Options:
  --preset <name>    Append a stack preset to AGENTS.md:
                     flutter-mvvm | nextjs-shadcn | python-kedro-ml | react-vite-ts
  --bundle <mode>    Which skills to copy into .agents/skills/ (default: all):
                     all  = all 84 skills (Matt Pocock + Poteto + Superpowers + Verification + Security + UI/UX + Titstack + Radhofan + skill-router + caveman + humanizer + context7)
                     core = core daily workflow skills only (56 skills)
                     Only skill-router, humanizer, and context7 are model-invoked; every other skill is user-invoked
                     (disable-model-invocation: true) and loaded on demand via the router.
                     none = do not copy skills
  --with-prompts     Also copy prompts/ into <target-dir>/<docs-dir>/prompts/
  --upgrade-defaults Append or refresh ONLY the Universal Workflow Defaults block
                     (<!-- BEGIN:radhofan-workflow-defaults --> ... <!-- END:radhofan-workflow-defaults -->)
                     in an existing <target-dir>/AGENTS.md plus workflow-managed docs/skills
                     without touching project-specific rules
  --stealth          Coworker-safe local overlay: symlinks .agents/skills + .claude/skills,
                     writes CLAUDE.local.md, initializes local .codegraph/, and hides all
                     injected paths in .git/info/exclude (zero changes to .gitignore, README.md,
                     AGENTS.md, or docs/)
  --unstealth        Remove a previously installed --stealth overlay and clean .git/info/exclude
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
STEALTH=0
UNSTEALTH=0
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
    --stealth)
      STEALTH=1
      shift
      ;;
    --unstealth)
      UNSTEALTH=1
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

if [[ "$STEALTH" -eq 1 && "$UNSTEALTH" -eq 1 ]]; then
  echo "error: --stealth and --unstealth are mutually exclusive" >&2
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

run_codegraph() {
  local target_dir="$1"
  if [[ "$SKIP_CODEGRAPH" -ne 0 ]]; then
    return 0
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    if ! command -v codegraph >/dev/null 2>&1; then
      echo "dry-run  npm install -g @colbymchenry/codegraph"
    fi
    if [[ -d "$target_dir/.codegraph" ]]; then
      echo "dry-run  codegraph sync $target_dir"
    else
      echo "dry-run  codegraph init --yes --local-only $target_dir"
    fi
    return 0
  fi
  if ! command -v codegraph >/dev/null 2>&1; then
    if command -v npm >/dev/null 2>&1; then
      echo "install  @colbymchenry/codegraph"
      npm install -g @colbymchenry/codegraph
    else
      echo "warn     codegraph CLI not found and npm is unavailable; install manually: npm install -g @colbymchenry/codegraph" >&2
    fi
  fi
  if command -v codegraph >/dev/null 2>&1; then
    if [[ -d "$target_dir/.codegraph" ]]; then
      echo "codegraph sync -> $target_dir"
      codegraph sync "$target_dir"
    else
      echo "codegraph init --yes --local-only -> $target_dir"
      codegraph init --yes --local-only "$target_dir"
    fi
  fi
}

# Handle --stealth / --unstealth (coworker-safe overlay hidden in .git/info/exclude)
if [[ "$STEALTH" -eq 1 || "$UNSTEALTH" -eq 1 ]]; then
  if [[ ! -d "$TARGET" ]]; then
    echo "error: target directory does not exist: $TARGET" >&2
    exit 2
  fi
  TARGET="$(cd "$TARGET" && pwd)"
  EXCLUDE_FILE="$TARGET/.git/info/exclude"
  SCRATCH_DIR="$HOME/.local/share/radhofan-workflow/workspaces/$(basename "$TARGET")"

  if [[ "$UNSTEALTH" -eq 1 ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "dry-run  remove stealth symlinks (.agents/skills, .claude/skills), CLAUDE.local.md, and .git/info/exclude block in $TARGET"
      exit 0
    fi
    if [[ -L "$TARGET/.agents/skills" ]]; then
      rm "$TARGET/.agents/skills"
      rmdir "$TARGET/.agents" 2>/dev/null || true
      echo "removed  $TARGET/.agents/skills"
    fi
    if [[ -L "$TARGET/.claude/skills" ]]; then
      rm "$TARGET/.claude/skills"
      rmdir "$TARGET/.claude" 2>/dev/null || true
      echo "removed  $TARGET/.claude/skills"
    fi
    if [[ -f "$TARGET/CLAUDE.local.md" ]] && grep -q "radhofan-workflow-stealth" "$TARGET/CLAUDE.local.md"; then
      rm "$TARGET/CLAUDE.local.md"
      echo "removed  $TARGET/CLAUDE.local.md"
    fi
    if [[ -f "$EXCLUDE_FILE" ]]; then
      python3 - "$EXCLUDE_FILE" <<'PY'
import pathlib, re, sys
p = pathlib.Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
updated = re.sub(
    r"\n?# BEGIN (?:racrail|racflow|radhofan-ai-coding-workflow) stealth.*?# END (?:racrail|racflow|radhofan-ai-coding-workflow) stealth\n?",
    "\n",
    text,
    flags=re.S,
).rstrip() + "\n"
p.write_text(updated, encoding="utf-8")
PY
      echo "cleaned  $EXCLUDE_FILE"
    fi
    echo "Done. Stealth overlay removed from $TARGET."
    exit 0
  fi

  # --stealth install
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "dry-run  stealth overlay -> $TARGET"
    echo "dry-link $TARGET/.agents/skills -> $REPO_ROOT/.agents/skills"
    echo "dry-link $TARGET/.claude/skills -> ../.agents/skills"
    echo "dry-file $TARGET/CLAUDE.local.md (universal defaults + scratch path $SCRATCH_DIR)"
    echo "dry-edit $EXCLUDE_FILE (add .agents/, .claude/, .codegraph/, CLAUDE.local.md)"
    run_codegraph "$TARGET"
    exit 0
  fi

  if [[ ! -d "$TARGET/.git" ]]; then
    echo "warn     $TARGET/.git not found; .git/info/exclude will not be updated (not a git clone)" >&2
  fi

  mkdir -p "$TARGET/.agents" "$TARGET/.claude" "$SCRATCH_DIR"
  if [[ -e "$TARGET/.agents/skills" && ! -L "$TARGET/.agents/skills" ]]; then
    echo "skip     $TARGET/.agents/skills (real directory already exists; leaving coworker skills untouched)"
  else
    ln -sfn "$REPO_ROOT/.agents/skills" "$TARGET/.agents/skills"
    echo "linked   $TARGET/.agents/skills -> $REPO_ROOT/.agents/skills"
  fi
  if [[ -e "$TARGET/.claude/skills" && ! -L "$TARGET/.claude/skills" ]]; then
    echo "skip     $TARGET/.claude/skills (real directory already exists)"
  else
    ln -sfn "../.agents/skills" "$TARGET/.claude/skills"
    echo "linked   $TARGET/.claude/skills -> ../.agents/skills"
  fi

  # Generate CLAUDE.local.md with workflow defaults and external scratch workspace pointer
  python3 - "$REPO_ROOT/template/AGENTS.md" "$TARGET/CLAUDE.local.md" "$SCRATCH_DIR" <<'PY'
import pathlib, re, sys
tpl = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
dst = pathlib.Path(sys.argv[2])
scratch = sys.argv[3]
m = re.search(
    r"<!-- BEGIN:radhofan-workflow-defaults -->.*?<!-- END:radhofan-workflow-defaults -->",
    tpl,
    flags=re.S,
)
body = m.group(0) if m else tpl
content = (
    "<!-- radhofan-workflow-stealth: local-only personal workflow overlay; ignored via .git/info/exclude -->\n\n"
    "# Local Workflow Overlay (Coworker-Safe Stealth Mode)\n\n"
    "Respect this repository's existing `AGENTS.md`, `CLAUDE.md`, `README.md`, and `docs/` first.\n"
    "Do NOT create workflow folders (`docs/features/`, `docs/GOTCHAS.md`, `MARKDOWN_RULES.md`) inside this repo.\n"
    f"Store personal Case D specs, plans, and tickets externally at:\n`{scratch}/features/<slug>/`\n\n"
    + body
    + "\n"
)
dst.write_text(content, encoding="utf-8")
PY
  echo "wrote    $TARGET/CLAUDE.local.md"

  if [[ -d "$TARGET/.git/info" ]]; then
    python3 - "$EXCLUDE_FILE" <<'PY'
import pathlib, re, sys
p = pathlib.Path(sys.argv[1])
text = p.read_text(encoding="utf-8") if p.exists() else ""
block = (
    "# BEGIN racrail stealth\n"
    ".agents/\n"
    ".claude/\n"
    ".codegraph/\n"
    "CLAUDE.local.md\n"
    "# END racrail stealth\n"
)
if re.search(r"# BEGIN (?:racrail|racflow|radhofan-ai-coding-workflow) stealth", text):
    updated = re.sub(
        r"# BEGIN (?:racrail|racflow|radhofan-ai-coding-workflow) stealth.*?# END (?:racrail|racflow|radhofan-ai-coding-workflow) stealth\n?",
        block,
        text,
        flags=re.S,
    )
else:
    sep = "\n" if text and not text.endswith("\n") else ""
    updated = text + sep + ("\n" if text.strip() else "") + block
p.write_text(updated, encoding="utf-8")
PY
    echo "updated  $EXCLUDE_FILE (stealth paths hidden from git status)"
  fi

  run_codegraph "$TARGET"
  echo "Done. Stealth overlay active in $TARGET (git status remains clean; remove anytime with --unstealth)."
  exit 0
fi

CORE_SKILLS=(
  ai-project-manager
  architect
  arena
  ask-matt
  benchmark-checklist
  blast-radius
  brainstorming
  case-a
  case-b
  case-c
  case-d
  caveman
  code-review
  codebase-design
  context7
  diagnosing-bugs
  domain-modeling
  dynamic-verify
  fast-ship
  formal-spec-check
  grill-me
  grill-with-docs
  grilling
  handoff
  how
  humanizer
  im-lost
  impeccable
  implement
  improve-codebase-architecture
  interrogate
  markdown-rules
  megacave
  meditate
  mutation-testing
  poteto-mode
  pr-readiness
  production-readiness-review
  property-based-testing
  retro
  security-audit
  security-sast-fix
  skill-router
  systematic-debugging
  tdd
  test-driven-development
  to-spec
  to-tickets
  ui-ux-pro-max
  ultracave
  unslop
  using-superpowers
  verification-before-completion
  wayfinder
  why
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
# (MARKDOWN_RULES.md, WORKFLOW.md, README_GUIDE.md, features/README.md, features/_template/*)
# without touching user docs or README.md.
while IFS= read -r -d '' file; do
  rel="${file#"$REPO_ROOT/template/"}"
  is_managed_doc=0
  case "$rel" in
    MARKDOWN_RULES.md|docs/WORKFLOW.md|docs/README_GUIDE.md|docs/features/README.md|docs/features/_template/*)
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
# When --upgrade-defaults is set, refresh workflow-managed custom/Poteto/verification/security/UI skills
# while skipping unrelated project-specific skills.
copy_skill() {
  local src="$1"
  local name="$2"
  local dst="$TARGET/.agents/skills/$name"
  if [[ "$UPGRADE_DEFAULTS" -eq 1 ]]; then
    case "$name" in
      case-a|case-b|case-c|case-d|im-lost|fast-ship|to-spec|to-tickets|code-review|production-readiness-review|pr-readiness|pr|markdown-rules|security-sast-fix|security-audit|ui-ux-pro-max|impeccable|property-based-testing|dynamic-verify|formal-spec-check|mutation-testing|how|why|unslop|blast-radius|interrogate|arena|architect|benchmark-checklist|poteto-mode|meditate|skill-router|using-superpowers|caveman|ultracave|megacave|humanizer|context7)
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

# 3a. On upgrade, switch a thin CLAUDE.md pointer to an @AGENTS.md import so Claude Code
# loads AGENTS.md (and the default-on rules in it) automatically. Custom CLAUDE.md files are left alone.
if [[ "$UPGRADE_DEFAULTS" -eq 1 && -f "$TARGET/CLAUDE.md" && "$DRY_RUN" -ne 1 ]]; then
  python3 - "$TARGET/CLAUDE.md" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1])
t = p.read_text(encoding="utf-8")
old = "Read and follow `AGENTS.md` first before planning, reading other Markdown files, or changing this repository."
new = ("`AGENTS.md` is imported below so Claude Code loads it automatically at session start. "
       "Follow it before planning, reading other Markdown files, or changing this repository.\n\n@AGENTS.md")
if "@AGENTS.md" not in t and old in t:
    p.write_text(t.replace(old, new, 1), encoding="utf-8")
    print(f"upgraded {p} (@AGENTS.md import)")
PY
fi

# 3b. On upgrade, hide every other racrail-managed skill from the always-on catalog in place
# (adds disable-model-invocation: true without overwriting local customizations).
if [[ "$UPGRADE_DEFAULTS" -eq 1 && "$BUNDLE" != "none" && "$DRY_RUN" -ne 1 ]]; then
  python3 - "$REPO_ROOT/.agents/skills" "$TARGET/.agents/skills" <<'PY'
import pathlib, sys
src, dst = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
for d in sorted(src.iterdir()):
    if not d.is_dir() or d.name in ("skill-router", "humanizer", "context7"):
        continue
    f = dst / d.name / "SKILL.md"
    if not f.is_file() or f.is_symlink():
        continue
    lines = f.read_text(encoding="utf-8").split("\n")
    if not lines or lines[0].strip() != "---":
        continue
    end = next((i for i in range(1, len(lines)) if lines[i].strip() == "---"), None)
    if end is None or any(l.replace(" ", "") == "disable-model-invocation:true" for l in lines[1:end]):
        continue
    fm = [l for l in lines[1:end] if not l.startswith("disable-model-invocation:")]
    f.write_text("\n".join([lines[0]] + fm + ["disable-model-invocation: true"] + lines[end:]), encoding="utf-8")
    print(f"hidden   {f} (user-invoked; loaded via skill-router)")
PY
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
run_codegraph "$TARGET"

echo "Done. Review $TARGET/AGENTS.md and $TARGET/README.md to fill in project specifics."
