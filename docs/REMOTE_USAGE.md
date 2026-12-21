<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Linux Package and Zero-Touch Usage

Install `racflow` once globally as a Linux package (inert by default), then attach or detach per repository with **0 tracked files and 0 untracked git clutter**.

## Package Installation

### 1. Rootless User Install (Any Linux Distro)

```bash
make install PREFIX="$HOME/.local"
racflow doctor
```

### 2. System-Wide Install

```bash
sudo make install PREFIX=/usr
racflow doctor
```

### 3. Arch Linux (`PKGBUILD`)

```bash
cd packaging
makepkg -si
racflow doctor
```

### 4. Debian, RPM, and Portable Tarball (`make dist`)

```bash
make dist
# Outputs to dist/:
#   racflow-2.1.0-linux-any.tar.gz (always)
#   racflow_2.1.0_all.deb / .rpm   (when nfpm or dpkg-deb is installed)
```

After installing the package, activate `racflow` only inside the repositories you choose with `racflow attach` (and remove it cleanly anytime with `racflow detach`). See [docs/TUTORIAL.md](TUTORIAL.md) for the full walkthrough.

## Installed Filesystem Layout

| Path | Purpose |
|---|---|
| `/usr/bin/racflow` (or `~/.local/bin/racflow`) | Single CLI entrypoint |
| `/usr/share/racflow/` (or `~/.local/share/racflow/`) | Immutable package payload (`skills/`, `plugin/`, `rules/`, `presets/`, `prompts/`, `enforcement/`, `template/`) |
| `~/.local/state/racflow/workspaces/<repo-id>/` | External per-repo XDG state (`features/<slug>/`, `profile.json`, personal notes) |
| `~/.config/racflow/` | User-level configuration |

## CLI Reference (Zero Files in Target Repo)

| Command | What it does |
|---|---|
| `racflow --help` | Lists and explains all commands (run `racflow <command> --help` for flags) |
| `racflow attach [--mode remote-first\|racflow-first] [--preset <p>]` | Attaches `racflow` to this repo only (live symlinks + `CLAUDE.local.md` hidden in `.git/info/exclude`, 0 git noise) |
| `racflow detach [--purge]` | Cleanly removes all injected links, `CLAUDE.local.md`, and `.git/info/exclude` block (0 leftover files) |
| `racflow status [--all]` | Shows attached/detached state, active mode, preset, and workspace (`--all` lists all attached repos) |
| `racflow doctor` | Verifies `RACFLOW_HOME`, skill count, plugin, rules, and installed verification tools |
| `racflow mode [remote-first\|racflow-first\|get\|clear] [--global]` | Controls style precedence (`remote-first` default: current codebase style always precedes `racflow`) |
| `racflow preset [list\|set <name>\|get\|show\|clear]` | Binds a stack preset (`nextjs-shadcn`, `flutter-mvvm`, `python-kedro-ml`, `react-vite-ts`) externally in `profile.json` |
| `racflow claude [args...]` | Launches Claude Code with `--plugin-dir` and `--append-system-prompt-file` mounted externally |
| `racflow workspace [path\|init <slug>\|list]` | *Agent-automated:* resolves or scaffolds Case D feature folders in `~/.local/state/racflow/workspaces/<repo-id>/features/<slug>/` |
| `racflow index [--unindex] [repo]` | *Agent-automated:* initializes/syncs CodeGraph (`.codegraph/`) and hides it in `.git/info/exclude` (`.gitignore` untouched) |
| `racflow scan [path] [--tool ...]` | *Agent-automated:* runs Tier 1 security scanners (`Semgrep`, `CodeQL` in `/tmp/`, `OSV-Scanner`, `Gitleaks`) |
| `racflow check <slug> [--stage spec\|tasks\|audit]` | *Agent-automated:* runs the Case D traceability gate against the external workspace or repo `docs/features/<slug>` |
| `racflow prompt [--cat] <name>` | *Agent-automated:* prints path or contents of packaged review/planning prompts |

## Harness Discovery and Precedence

### 1. Antigravity, Codex CLI, Gemini CLI, and Cursor

`racflow attach` symlinks packaged skills into `.agents/skills` (without overwriting existing repo skills) and hides the links in `.git/info/exclude`. In `remote-first` mode (default), the target repository's own rules and conventions always take precedence on conflicts.

### 2. Claude Code

`racflow attach` symlinks `.claude/skills` and writes a private `CLAUDE.local.md` hidden in `.git/info/exclude`. You can also launch `racflow claude` to mount the packaged plugin and rules externally via `--plugin-dir` and `--append-system-prompt-file`, exporting `RACFLOW_WORKSPACE` for Case D docs.

### 3. Clean Removal

Running `racflow detach` inside an attached repository removes every injected symlink, the managed `CLAUDE.local.md`, and the `.git/info/exclude` block, leaving 0 leftover files.
