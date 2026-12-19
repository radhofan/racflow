<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Tutorial: Global Linux Install, Attach/Detach, and Precedence Modes

Install `racflow` once on Linux (inert by default — zero bleed into unrelated repos or casual chats), then **attach** it only to the repositories you choose with **0 git status noise**, and **detach** cleanly anytime.

## Step 1: Install `racflow` Globally on Linux

Installing the package only installs `/usr/bin/racflow` and `/usr/share/racflow/`. It does **not** activate `racflow` in any repository until you run `racflow attach`.

### 1. System-Wide Global Install (All Linux Distros)

```bash
sudo make install PREFIX=/usr
```

### 2. Arch Linux Native Package (`pacman`)

```bash
cd packaging
makepkg -si
```

### 3. Debian / Ubuntu / Fedora Package (`make dist`)

```bash
make dist
# Debian / Ubuntu:
sudo dpkg -i dist/racflow_*_all.deb
# Fedora / RHEL (when built with nfpm):
sudo rpm -i dist/racflow-*.rpm
```

### 4. Rootless User Install (No `sudo`)

```bash
make install PREFIX="$HOME/.local"
```

Verify the binary:

```bash
racflow doctor
```

## Step 2: Attach to a Repo (`racflow attach`)

Go into any open-source fork, team repo, or personal project and attach `racflow`:

```bash
cd /path/to/any-repo
racflow attach
```

What `racflow attach` does:

1. Activates **`repo-first`** mode by default — the target repository's existing codebase style, architecture, naming, formatting, linter/typechecker configs, folder layout, and docs **always precede `racflow`**.
2. Symlinks packaged skills into `.agents/skills` and `.claude/skills` (never overwriting existing repo skills) and writes a private `CLAUDE.local.md` so Antigravity, Claude Code, Codex, Gemini CLI, and Cursor discover `racflow` **only in this repo**.
3. Hides every injected path + `.codegraph/` inside **`.git/info/exclude`** (Git's private per-clone ignore file — `.gitignore` is untouched and `git status` stays 100% clean).
4. Initializes local CodeGraph (pass `--skip-codegraph` to skip).

Attach with explicit mode or stack preset:

```bash
racflow attach --mode repo-first
racflow attach --mode racflow-first --preset nextjs-shadcn
```

## Step 3: Check State & Switch Precedence Mode

### 1. Check Attached Status

```bash
racflow status          # State, mode, preset, workspace for current repo
racflow status --all    # List every currently attached repo on this machine
```

### 2. Switch Style Precedence Mode Anytime

```bash
racflow mode                        # Show active mode (default: repo-first)
racflow mode repo-first             # Current codebase style always precedes racflow
racflow mode racflow-first          # Full racflow conventions precede (personal repos)
racflow mode repo-first --global    # Set global default across all repos
racflow mode clear                  # Remove per-repo override
```

## Step 4: Daily Capabilities (0 Tracked Files in Repo)

```bash
# External Case D feature workspace (in ~/.local/state/racflow/workspaces/<repo-id>/)
racflow workspace init fix-oauth-pkce
racflow check fix-oauth-pkce

# Tier 1 security scan (Semgrep, CodeQL in /tmp/, OSV-Scanner, Gitleaks)
racflow scan .

# Launch Claude Code with explicit mode override
racflow claude --mode repo-first
```

## Step 5: Detach Cleanly (`racflow detach`)

When you finish working on a repo (or want to turn `racflow` off for it):

```bash
racflow detach
```

`racflow detach` removes every injected symlink, the managed `CLAUDE.local.md`, and the `.git/info/exclude` block, leaving **0 leftover files** in the repository. Add `--purge` to also delete its external XDG workspace (`~/.local/state/racflow/workspaces/<repo-id>/`).

> [!NOTE]
> If you explicitly want `racflow` active globally across *every* repo without running `racflow attach`, opt in with `racflow install --all` (and undo with `racflow uninstall --all`).
