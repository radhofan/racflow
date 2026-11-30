#!/usr/bin/env bash
# Validates radhofan-ai-coding-workflow structure, skill frontmatter,
# MARKDOWN_RULES.md compliance, symlinks, and shell scripts.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ERRORS=0

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  ERRORS=$((ERRORS + 1))
}

pass() {
  printf 'PASS: %s\n' "$1"
}

# 1. Required files
REQUIRED_FILES=(
  "AGENTS.md"
  "CLAUDE.md"
  "MARKDOWN_RULES.md"
  "README.md"
  "template/AGENTS.md"
  "template/CLAUDE.md"
  "template/MARKDOWN_RULES.md"
  "template/README.md"
  "template/skills-lock.json"
  "template/.env.example"
  "template/deprecated/README.md"
  "template/docs/WORKFLOW.md"
  "template/docs/README_GUIDE.md"
  "template/docs/GLOSSARY.md"
  "template/docs/GOTCHAS.md"
  "template/docs/ROADMAP.md"
  "template/docs/adr/README.md"
  "template/docs/features/README.md"
  "template/docs/features/_template/SPEC.md"
  "template/docs/features/_template/PLAN.md"
  "template/docs/features/_template/TASKS.md"
  "template/docs/features/_template/wayfinder/MAP.md"
  "template/docs/features/_template/wayfinder/ANSWERS.md"
  "prompts/planning.md"
  "prompts/critical-plan-review.md"
  "prompts/production-readiness-review.md"
  "prompts/plan-template.html"
  "presets/flutter-mvvm.md"
  "presets/nextjs-shadcn.md"
  "presets/python-kedro-ml.md"
  "presets/react-vite-ts.md"
  "enforcement/claude-settings.example.json"
  "enforcement/block-git-writes.sh"
  "enforcement/codex-default.rules"
  "enforcement/pre-commit"
  "scripts/init-project.sh"
  "scripts/sync-skills.sh"
  "scripts/security-scan.sh"
  "scripts/validate.sh"
  ".agents/skills/security-sast-fix/scripts/security-scan.sh"
  "docs/WORKFLOW.md"
  "docs/SKILLS.md"
  "docs/SECURITY.md"
  "docs/README_GUIDE.md"
  "docs/ENFORCEMENT.md"
  "docs/THIRD_PARTY_NOTICES.md"
)

for rel in "${REQUIRED_FILES[@]}"; do
  if [[ ! -f "$REPO_ROOT/$rel" ]]; then
    fail "missing required file: $rel"
  fi
done
pass "checked ${#REQUIRED_FILES[@]} required files"

# 2. Verify .claude/skills symlink
if [[ ! -L "$REPO_ROOT/.claude/skills" ]]; then
  fail ".claude/skills is not a symlink"
else
  link_target="$(readlink "$REPO_ROOT/.claude/skills")"
  if [[ "$link_target" != "../.agents/skills" ]]; then
    fail ".claude/skills points to '$link_target' instead of '../.agents/skills'"
  else
    pass ".claude/skills symlink -> ../.agents/skills"
  fi
fi

# 3. Validate every SKILL.md frontmatter (name + description)
skill_count=0
for skill_dir in "$REPO_ROOT/.agents/skills"/*; do
  [[ -d "$skill_dir" ]] || continue
  skill_count=$((skill_count + 1))
  skill_md="$skill_dir/SKILL.md"
  if [[ ! -f "$skill_md" ]]; then
    fail "missing SKILL.md in $skill_dir"
    continue
  fi
  python3 - "$skill_md" <<'PY' || fail "invalid frontmatter in $skill_md"
import sys, pathlib
p = pathlib.Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
lines = text.splitlines()
if not lines or lines[0].strip() != "---":
    sys.exit(1)
end = None
for i in range(1, len(lines)):
    if lines[i].strip() == "---":
        end = i
        break
if end is None:
    sys.exit(1)
fm = "\n".join(lines[1:end])
if "name:" not in fm or "description:" not in fm:
    sys.exit(1)
PY
done
pass "validated $skill_count skills under .agents/skills/"

# 4. Validate MARKDOWN_RULES.md compliance on repo-authored docs
SENTINEL='<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->'
MD_FILES=()
while IFS= read -r -d '' f; do
  MD_FILES+=("$f")
done < <(find "$REPO_ROOT" -maxdepth 1 -name '*.md' -print0)
while IFS= read -r -d '' f; do
  MD_FILES+=("$f")
done < <(find "$REPO_ROOT/docs" "$REPO_ROOT/presets" "$REPO_ROOT/prompts" "$REPO_ROOT/template" -name '*.md' -print0)

md_checked=0
for f in "${MD_FILES[@]}"; do
  md_checked=$((md_checked + 1))
  rel="${f#"$REPO_ROOT/"}"
  first_line="$(head -n 1 "$f")"
  if [[ "$first_line" != "$SENTINEL" ]]; then
    fail "$rel missing top AI agent sentinel comment"
  fi
  if grep -qE '^>' "$f"; then
    fail "$rel contains forbidden '>' blockquote"
  fi
  # Check fenced code blocks: every opening fence must be ```bash (ignoring closing ```)
  python3 - "$f" "$rel" <<'PY' || ERRORS=$((ERRORS + 1))
import sys, pathlib
p = pathlib.Path(sys.argv[1])
rel = sys.argv[2]
in_code = False
bad = False
for idx, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
    s = line.strip()
    if s.startswith("```"):
        if not in_code:
            if s != "```bash":
                print(f"FAIL: {rel}:{idx} code fence '{s}' must be '```bash'", file=sys.stderr)
                bad = True
            in_code = True
        else:
            in_code = False
    elif not in_code and s.startswith("### "):
        heading = s[4:].strip()
        if not heading or not heading[0].isdigit():
            print(f"FAIL: {rel}:{idx} H3 heading '{s}' must start with a number (e.g. '### 1.')", file=sys.stderr)
            bad = True
if bad:
    sys.exit(1)
PY
done
pass "validated MARKDOWN_RULES.md on $md_checked markdown files"

# 5. Validate JSON files
for jf in "$REPO_ROOT/template/skills-lock.json" "$REPO_ROOT/enforcement/claude-settings.example.json"; do
  python3 -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$jf" || fail "invalid JSON: $jf"
done
pass "validated JSON files"

# 6. Validate shell scripts syntax
for sf in "$REPO_ROOT/scripts"/*.sh "$REPO_ROOT/.agents/skills/security-sast-fix/scripts/security-scan.sh" "$REPO_ROOT/enforcement/block-git-writes.sh" "$REPO_ROOT/enforcement/pre-commit"; do
  bash -n "$sf" || fail "bash syntax error in $sf"
done
pass "validated shell scripts with bash -n"

# 7. Ensure no .env secrets accidentally exist
if find "$REPO_ROOT" -name '.env' -o -name '.env.local' | grep -q .; then
  fail "found .env or .env.local inside template repository"
else
  pass "no .env secrets present"
fi

if [[ "$ERRORS" -gt 0 ]]; then
  printf '\nValidation failed with %d error(s).\n' "$ERRORS" >&2
  exit 1
fi

printf '\nAll validation checks passed.\n'
