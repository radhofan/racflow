<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Hard Enforcement Guardrails

Rules written in `AGENTS.md` are instructions that an agent can still forget or slip past. The files under `enforcement/` turn the highest-risk boundaries into mechanical locks inside a project. All enforcement files are optional and never touch global config unless you choose to install them.

## Available Guardrails

| File | Target Tool | What it enforces<img width="330" height="0"> |
|---|---|---|
| `enforcement/claude-settings.example.json` | Claude Code | denies all git write and restore commands, `rm -rf`, and reading `.env` files, and wires the PreToolUse bash hook |
| `enforcement/block-git-writes.sh` | Claude Code PreToolUse hook | allows read-only git (`status`, `diff`, `log`, `show`, `rev-parse`) and blocks every git write or `git restore` command with exit code 2 |
| `enforcement/codex-default.rules` | Codex | allows read-only git commands and forbids git writes, `git restore`, and `rm -rf` |
| `enforcement/pre-commit` | Git hook (user-run) | blocks your local commit when the repo's configured verification command fails |

## How to Enable in a Project

### 1. Claude Code Project Guardrails

Copy the settings example and hook script into your project's `.claude/` folder:

```bash
mkdir -p .claude/hooks
cp /path/to/radhofan-ai-coding-workflow/enforcement/block-git-writes.sh .claude/hooks/block-git-writes.sh
chmod +x .claude/hooks/block-git-writes.sh
cp /path/to/radhofan-ai-coding-workflow/enforcement/claude-settings.example.json .claude/settings.local.json
```

Update the hook command path inside `.claude/settings.local.json` to `bash .claude/hooks/block-git-writes.sh`.

### 2. Codex Project Rules

Copy `codex-default.rules` into your trusted project's `.codex/rules/` folder:

```bash
mkdir -p .codex/rules
cp /path/to/radhofan-ai-coding-workflow/enforcement/codex-default.rules .codex/rules/default.rules
```

### 3. Optional Pre-Commit Verification Gate

Install the hook inside `.git/hooks/pre-commit` and store your repo's check command inside `.git/workflow-test-cmd` (kept out of version control):

```bash
cp /path/to/radhofan-ai-coding-workflow/enforcement/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
echo "npm run typecheck && npm test" > .git/workflow-test-cmd
```

To test the git-write blocker manually without risking your repo:

```bash
printf '{"tool_input":{"command":"git restore ."}}' | bash enforcement/block-git-writes.sh
printf '{"tool_input":{"command":"git status"}}' | bash enforcement/block-git-writes.sh
```
