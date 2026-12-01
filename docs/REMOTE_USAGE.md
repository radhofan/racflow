<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Remote and Coworker-Safe Usage

You do not have to stamp or upgrade a coworker's repository to use `radhofan-ai-coding-workflow`. Choose the operating mode that matches who owns the repository.

## Three Operating Modes

| Mode | Files added to target repo | Git status impact | Best for |
|---|---|---|---|
| **1. Stamped** (`init-project.sh`) | `AGENTS.md`, `CLAUDE.md`, `.agents/skills/`, `docs/` | Tracked in git | Your own projects (`WISH`, `WISH-AI`, `finance_system_mock`) |
| **2. Zero-Touch Remote** (`install-remote.sh`) | **0 files** inside target repo | Completely untouched | Coworker repos, quick PRs, open-source contributions |
| **3. Stealth Overlay** (`init-project.sh --stealth`) | Symlinks + `CLAUDE.local.md` + `.codegraph/` hidden in `.git/info/exclude` | **0 dirty files** (`.gitignore` untouched) | Long-term daily work on a coworker's repo where you also want local CodeGraph |

## Mode 2: Zero-Touch Remote / Plugin Mode (0 Files in Target Repo)

Keep `radhofan-ai-coding-workflow` cloned in one central folder on your machine and register it once at user scope (opt-in — never runs automatically):

```bash
# Preview without modifying anything:
./scripts/install-remote.sh --all --dry-run

# Register for Antigravity, Claude Code (claude-rw), and Codex/Gemini/Cursor:
./scripts/install-remote.sh --all
```

What each harness gets:

### 1. Antigravity

`--antigravity` adds `/path/to/radhofan-ai-coding-workflow/.agents/skills` to `~/.gemini/config/skills.json`. Because Antigravity resolves **Workspace > Global**, a coworker's repo rules and skills always take precedence on conflicts while your workflow skills remain available everywhere.

### 2. Claude Code (`claude-rw`)

`--claude` installs `~/.local/bin/claude-rw`, which launches Claude Code from any coworker repo with your workflow mounted externally:

```bash
cd /path/to/coworker-repo
claude-rw
```

Under the hood it sets `CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1` and passes `--plugin-dir <workflow>/.agents/plugin` and `--add-dir <workflow>`, loading all skills and rules with zero files inside the coworker's directory.

### 3. Codex CLI, Gemini CLI, and Cursor

`--agents-global` symlinks every skill from `.agents/skills/` into `~/.agents/skills/`, which Codex CLI, Gemini CLI, and Cursor discover natively across all workspaces.

### 4. Uninstalling Remote Registrations

```bash
./scripts/install-remote.sh --all --uninstall
```

## Mode 3: Stealth Local Overlay (`--stealth` via `.git/info/exclude`)

When working daily inside a coworker's git clone and you want local CodeGraph indexing (`.codegraph/`) plus live-symlinked skills without touching `.gitignore` or dirtying `git status`:

```bash
# Preview stealth overlay:
./scripts/init-project.sh --stealth --dry-run /path/to/coworker-repo

# Apply stealth overlay (0 changes to .gitignore, README.md, AGENTS.md, or docs/):
./scripts/init-project.sh --stealth /path/to/coworker-repo

# Remove stealth overlay completely:
./scripts/init-project.sh --unstealth /path/to/coworker-repo
```

What `--stealth` does:

1. Symlinks `.agents/skills` -> `<workflow-repo>/.agents/skills` and `.claude/skills` -> `../.agents/skills` (so `git pull` on your workflow repo updates every stealth repo automatically).
2. Writes your local defaults to `CLAUDE.local.md` (natively read by Claude Code alongside any existing `CLAUDE.md`) without touching `AGENTS.md`, `CLAUDE.md`, `README.md`, or `docs/`.
3. Initializes local `.codegraph/` (`codegraph init --yes --local-only`, unless `--skip-codegraph` is passed).
4. Adds a managed ignore block inside **`.git/info/exclude`** (Git's private per-clone ignore file that is never committed and never visible to coworkers).

## External Scratch Workspace for Case C Docs

When working in Zero-Touch Remote or Stealth mode on a coworker's repo, NEVER create `docs/features/` inside their repository unless they want it committed. Store your personal `SPEC.md`, `PLAN.md`, `TASKS.md`, and `GOTCHAS.md` outside the repo:

```bash
~/.local/share/radhofan-workflow/workspaces/<repo-name>/features/<slug>/
```
