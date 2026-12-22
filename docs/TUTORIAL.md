<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Tutorial: Global Linux Install, Attach/Detach, and Precedence Modes

Install `racrail` once on Linux (inert by default — zero bleed into unrelated repos or casual chats), then **attach** it only to the repositories you choose with **0 git status noise**, and **detach** cleanly anytime.

## Step 1: Install `racrail` Globally on Linux

Installing the package only installs `/usr/bin/racrail` and `/usr/share/racrail/`. It does **not** activate `racrail` in any repository until you run `racrail attach`.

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
sudo dpkg -i dist/racrail_*_all.deb
# Fedora / RHEL (when built with nfpm):
sudo rpm -i dist/racrail-*.rpm
```

### 4. Rootless User Install (No `sudo`)

```bash
make install PREFIX="$HOME/.local"
```

Verify the binary:

```bash
racrail doctor
```

## Step 2: Attach to a Repo (`racrail attach`)

Go into any open-source fork, team repo, or personal project and attach `racrail`:

```bash
cd /path/to/any-repo
racrail attach
```

What `racrail attach` does:

1. Activates **`remote-first`** mode by default — the target repository's existing codebase style, architecture, naming, formatting, linter/typechecker configs, folder layout, and docs **always precede `racrail`**.
2. Symlinks packaged skills into `.agents/skills` and `.claude/skills` (never overwriting existing repo skills) and writes a private `CLAUDE.local.md` so Antigravity, Claude Code, Codex, Gemini CLI, and Cursor discover `racrail` **only in this repo**.
3. Hides every injected path + `.codegraph/` inside **`.git/info/exclude`** (Git's private per-clone ignore file — `.gitignore` is untouched and `git status` stays 100% clean).
4. Initializes local CodeGraph (pass `--skip-codegraph` to skip).

Attach with explicit mode or stack preset:

```bash
racrail attach --mode remote-first
racrail attach --mode racrail-first --preset nextjs-shadcn
```

## Step 3: Check State & Switch Precedence Mode

### 1. Check Attached Status

```bash
racrail status          # State, mode, preset, workspace for current repo
racrail status --all    # List every currently attached repo on this machine
```

### 2. Switch Style Precedence Mode Anytime

```bash
racrail mode                        # Show active mode (default: remote-first)
racrail mode remote-first           # Current codebase style always precedes racrail
racrail mode racrail-first          # Full racrail conventions precede (personal repos)
racrail mode remote-first --global  # Set global default across all repos
racrail mode clear                  # Remove per-repo override
```

## Step 4: Detach Cleanly (`racrail detach`)

Once attached, AI agents automatically run external workspaces (`racrail workspace`), CodeGraph indexing (`racrail index`), Tier 1 security scans (`racrail scan`), and Case D traceability gates (`racrail check`) as needed. Run `racrail --help` anytime to list and explain every command.

When you finish working on a repo (or want to turn `racrail` off for it):

```bash
racrail detach
```

`racrail detach` removes every injected symlink, the managed `CLAUDE.local.md`, and the `.git/info/exclude` block, leaving **0 leftover files** in the repository. Add `--purge` to also delete its external XDG workspace (`~/.local/state/racrail/workspaces/<repo-id>/`).
