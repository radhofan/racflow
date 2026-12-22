#!/usr/bin/env bash
# Validates racrail structure, skill frontmatter,
# Split-Mode MARKDOWN_RULES.md compliance, plugin manifests, SVG assets, symlinks, and shell scripts.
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
  "Makefile"
  "bin/racrail"
  "rules/workflow-defaults.md"
  "packaging/PKGBUILD"
  "packaging/nfpm.yaml"
  "packaging/build-packages.sh"
  ".claude-plugin/plugin.json"
  ".agents/plugin/plugin.json"
  ".agents/plugin/.claude-plugin/plugin.json"
  "docs/assets/racrail-banner-light.svg"
  "docs/assets/racrail-banner-dark.svg"
  "docs/assets/racrail-trust-pyramid-light.svg"
  "docs/assets/racrail-trust-pyramid-dark.svg"
  "docs/assets/racrail-workflow-light.svg"
  "docs/assets/racrail-workflow-dark.svg"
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
  "template/docs/features/_template/ORIGIN.md"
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
  "scripts/install-remote.sh"
  "scripts/sync-skills.sh"
  "scripts/security-scan.sh"
  "scripts/test-traceability.sh"
  "scripts/validate.sh"
  ".agents/skills/case-d/scripts/check-traceability.sh"
  ".agents/skills/security-sast-fix/scripts/security-scan.sh"
  "docs/ROADMAP.md"
  "docs/WORKFLOW.md"
  "docs/SKILLS.md"
  "docs/SECURITY.md"
  "docs/REMOTE_USAGE.md"
  "docs/TUTORIAL.md"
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

# 2. Verify symlinks (.claude/skills + .agents/plugin/*)
check_symlink() {
  local link_path="$1"
  local expected="$2"
  if [[ ! -L "$REPO_ROOT/$link_path" ]]; then
    fail "$link_path is not a symlink"
  else
    local actual
    actual="$(readlink "$REPO_ROOT/$link_path")"
    if [[ "$actual" != "$expected" ]]; then
      fail "$link_path points to '$actual' instead of '$expected'"
    else
      pass "$link_path -> $expected"
    fi
  fi
}

check_symlink ".claude/skills" "../.agents/skills"
check_symlink ".agents/plugin/skills" "../skills"
check_symlink ".agents/plugin/rules/AGENTS.md" "../../../rules/workflow-defaults.md"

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

# 4. Validate Split-Mode MARKDOWN_RULES.md compliance on repo-authored docs
SENTINEL='<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->'
MD_FILES=()
while IFS= read -r -d '' f; do
  MD_FILES+=("$f")
done < <(find "$REPO_ROOT" -maxdepth 1 -name '*.md' ! -name 'CLAUDE.local.md' -print0)
while IFS= read -r -d '' f; do
  MD_FILES+=("$f")
done < <(find "$REPO_ROOT/docs" "$REPO_ROOT/presets" "$REPO_ROOT/prompts" "$REPO_ROOT/rules" "$REPO_ROOT/template" -name '*.md' -print0)

md_checked=0
for f in "${MD_FILES[@]}"; do
  md_checked=$((md_checked + 1))
  rel="${f#"$REPO_ROOT/"}"
  first_line="$(head -n 1 "$f")"
  if [[ "$first_line" != "$SENTINEL" ]]; then
    fail "$rel missing top AI agent sentinel comment"
  fi
  python3 - "$f" "$rel" <<'PY' || ERRORS=$((ERRORS + 1))
import re, sys, pathlib
p = pathlib.Path(sys.argv[1])
rel = sys.argv[2]
is_readme = rel in ("README.md", "template/README.md")
in_code = False
in_alert = False
bad = False
alert_re = re.compile(r"^>\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*$")
for idx, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
    s = line.strip()
    if s.startswith("```"):
        in_alert = False
        if not in_code:
            lang = s[3:].strip()
            if not lang:
                print(f"FAIL: {rel}:{idx} opening code fence must declare a language (e.g. '```bash')", file=sys.stderr)
                bad = True
            if is_readme and lang.lower() == "mermaid":
                print(f"FAIL: {rel}:{idx} README.md must use custom SVG/PNG assets in docs/assets/, not mermaid", file=sys.stderr)
                bad = True
            in_code = True
        else:
            in_code = False
        continue
    if in_code:
        continue
    if s.startswith(">"):
        if alert_re.match(s):
            in_alert = True
        elif not in_alert:
            print(f"FAIL: {rel}:{idx} unstructured '>' blockquote is forbidden (use GitHub Alerts like '> [!NOTE]' only)", file=sys.stderr)
            bad = True
    else:
        in_alert = False
    if not is_readme and s.startswith("### "):
        heading = s[4:].strip()
        if not heading or not heading[0].isdigit():
            print(f"FAIL: {rel}:{idx} internal doc H3 heading '{s}' must start with a number (e.g. '### 1.')", file=sys.stderr)
            bad = True
if bad:
    sys.exit(1)
PY
done
pass "validated Split-Mode MARKDOWN_RULES.md on $md_checked markdown files"

# 5. Validate SVG assets are well-formed XML with zero NaN path coordinates
svg_count=0
for svg in "$REPO_ROOT/docs/assets"/*.svg; do
  [[ -f "$svg" ]] || continue
  svg_count=$((svg_count + 1))
  python3 -c 'import pathlib, xml.etree.ElementTree as ET, sys
p = pathlib.Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
ET.fromstring(text)
if "NaN" in text or "Infinity" in text:
    sys.exit(1)
' "$svg" || fail "invalid SVG XML or NaN coordinates: $svg"
done
pass "validated $svg_count SVG asset(s) under docs/assets/"

# 6. Validate JSON files (including plugin manifests)
for jf in \
  "$REPO_ROOT/template/skills-lock.json" \
  "$REPO_ROOT/enforcement/claude-settings.example.json" \
  "$REPO_ROOT/.claude-plugin/plugin.json" \
  "$REPO_ROOT/.agents/plugin/plugin.json" \
  "$REPO_ROOT/.agents/plugin/.claude-plugin/plugin.json"; do
  python3 -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$jf" || fail "invalid JSON: $jf"
done
pass "validated JSON files & plugin manifests"

# 7. Validate shell scripts syntax
for sf in "$REPO_ROOT/bin/racrail" "$REPO_ROOT/packaging/build-packages.sh" "$REPO_ROOT/scripts"/*.sh "$REPO_ROOT/.agents/skills/case-d/scripts/check-traceability.sh" "$REPO_ROOT/.agents/skills/security-sast-fix/scripts/security-scan.sh" "$REPO_ROOT/enforcement/block-git-writes.sh" "$REPO_ROOT/enforcement/pre-commit"; do
  bash -n "$sf" || fail "bash syntax error in $sf"
done
pass "validated shell scripts with bash -n"

# 7b. Run Case D traceability gate tests & template smoke check
if bash "$REPO_ROOT/scripts/test-traceability.sh" >/dev/null 2>&1 \
  && bash "$REPO_ROOT/.agents/skills/case-d/scripts/check-traceability.sh" "$REPO_ROOT/template/docs/features/_template" >/dev/null 2>&1; then
  pass "Case D traceability gate tests & _template check"
else
  fail "Case D traceability gate tests or _template check failed"
fi

# 7c. Staged Linux package install + zero-repo-footprint CLI smoke test
PKG_TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/racrail-pkg.XXXXXX")"
trap 'rm -rf "$PKG_TEST_DIR"' EXIT
SAMPLE_REPO="$PKG_TEST_DIR/oss-fork"
FAKE_HOME="$PKG_TEST_DIR/home"
STAGE_ROOT="$PKG_TEST_DIR/stage"
mkdir -p "$SAMPLE_REPO/.git/info" "$FAKE_HOME"
if make -C "$REPO_ROOT" install DESTDIR="$STAGE_ROOT" PREFIX="/usr" >/dev/null 2>&1; then
  RACRAIL_BIN="$STAGE_ROOT/usr/bin/racrail"
  if HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" doctor >/dev/null 2>&1 \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" status "$SAMPLE_REPO" | grep -q '^state:.*detached$' \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" attach --skip-codegraph "$SAMPLE_REPO" >/dev/null 2>&1 \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" status "$SAMPLE_REPO" | grep -q '^state:.*attached$' \
    && [[ -L "$SAMPLE_REPO/.agents/skills" && -L "$SAMPLE_REPO/.claude/skills" && -f "$SAMPLE_REPO/CLAUDE.local.md" ]] \
    && grep -q 'ACTIVE RACRAIL MODE.*remote-first' "$SAMPLE_REPO/CLAUDE.local.md" \
    && grep -q '^\.agents/skills$' "$SAMPLE_REPO/.git/info/exclude" \
    && grep -q '^\.codegraph/$' "$SAMPLE_REPO/.git/info/exclude" \
    && [[ "$(HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" mode "$SAMPLE_REPO")" == "remote-first" ]] \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" mode racrail-first "$SAMPLE_REPO" >/dev/null 2>&1 \
    && grep -q 'ACTIVE RACRAIL MODE.*racrail-first' "$SAMPLE_REPO/CLAUDE.local.md" \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" mode clear "$SAMPLE_REPO" >/dev/null 2>&1 \
    && [[ "$(HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" mode "$SAMPLE_REPO")" == "remote-first" ]] \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" workspace init demo-feature "$SAMPLE_REPO" >/dev/null 2>&1 \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" preset set nextjs-shadcn "$SAMPLE_REPO" >/dev/null 2>&1 \
    && (cd "$SAMPLE_REPO" && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" check demo-feature >/dev/null 2>&1) \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" detach "$SAMPLE_REPO" >/dev/null 2>&1 \
    && HOME="$FAKE_HOME" XDG_STATE_HOME="$FAKE_HOME/.local/state" XDG_CONFIG_HOME="$FAKE_HOME/.config" "$RACRAIL_BIN" status "$SAMPLE_REPO" | grep -q '^state:.*detached$' \
    && ! grep -q '# BEGIN racrail-exclude' "$SAMPLE_REPO/.git/info/exclude" \
    && [[ -z "$(find "$SAMPLE_REPO" -mindepth 1 -maxdepth 2 ! -path "$SAMPLE_REPO/.git" ! -path "$SAMPLE_REPO/.git/*")" ]]; then
    pass "staged Linux package install & attach/detach zero-footprint lifecycle test"
  else
    fail "staged Linux package attach/detach lifecycle test failed"
  fi
else
  fail "make install DESTDIR staging failed"
fi

# 8. Ensure no .env secrets accidentally exist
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
