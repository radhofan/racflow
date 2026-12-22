<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Linux Package and Zero-Touch Usage

Install `racrail` once globally as a Linux package (inert by default), then attach or detach per repository with **0 tracked files and 0 untracked git clutter**.

## Package Installation

### 1. Rootless User Install (Any Linux Distro)

```bash
make install PREFIX="$HOME/.local"
racrail doctor
```

### 2. System-Wide Install

```bash
sudo make install PREFIX=/usr
racrail doctor
```

### 3. Arch Linux (`PKGBUILD`)

```bash
cd packaging
makepkg -si
racrail doctor
```

### 4. Debian, RPM, and Portable Tarball (`make dist`)

```bash
make dist
# Outputs to dist/:
#   racrail-2.1.0-linux-any.tar.gz (always)
#   racrail_2.1.0_all.deb / .rpm   (when nfpm or dpkg-deb is installed)
```

After installing the package, activate `racrail` only inside the repositories you choose with `racrail attach` (and remove it cleanly anytime with `racrail detach`). See [docs/TUTORIAL.md](TUTORIAL.md) for the full walkthrough.

## Installed Filesystem Layout

| Path | Purpose |
|---|---|
| `/usr/bin/racrail` (or `~/.local/bin/racrail`) | Single CLI entrypoint |
| `/usr/share/racrail/` (or `~/.local/share/racrail/`) | Immutable package payload (`skills/`, `plugin/`, `rules/`, `presets/`, `prompts/`, `enforcement/`, `template/`) |
| `~/.local/state/racrail/workspaces/<repo-id>/` | External per-repo XDG state (`features/<slug>/`, `profile.json`, personal notes) |

On upgrades from Racflow, Racrail reads the existing `racflow` XDG workspace and config directories when the corresponding `racrail` directories are absent. It also accepts existing `racflow-first` settings and reports them as `racrail-first`.
| `~/.config/racrail/` | User-level configuration |

## CLI Reference (Zero Files in Target Repo)

| Command | What it does |
|---|---|
| `racrail --help` | Lists and explains all commands (run `racrail <command> --help` for flags) |
| `racrail attach [--mode remote-first\|racrail-first] [--preset <p>]` | Attaches `racrail` to this repo only (live symlinks + `CLAUDE.local.md` hidden in `.git/info/exclude`, 0 git noise) |
| `racrail detach [--purge]` | Cleanly removes all injected links, `CLAUDE.local.md`, and `.git/info/exclude` block (0 leftover files) |
| `racrail status [--all]` | Shows attached/detached state, active mode, preset, and workspace (`--all` lists all attached repos) |
| `racrail doctor` | Verifies `RACRAIL_HOME`, skill count, plugin, rules, and installed verification tools |
| `racrail mode [remote-first\|racrail-first\|get\|clear] [--global]` | Controls style precedence (`remote-first` default: current codebase style always precedes `racrail`) |
| `racrail preset [list\|set <name>\|get\|show\|clear]` | Binds a stack preset (`nextjs-shadcn`, `flutter-mvvm`, `python-kedro-ml`, `react-vite-ts`) externally in `profile.json` |
| `racrail claude [args...]` | Launches Claude Code with `--plugin-dir` and `--append-system-prompt-file` mounted externally |
| `racrail workspace [path\|init <slug>\|list]` | *Agent-automated:* resolves or scaffolds Case D feature folders in `~/.local/state/racrail/workspaces/<repo-id>/features/<slug>/` |
| `racrail index [--unindex] [repo]` | *Agent-automated:* initializes/syncs CodeGraph (`.codegraph/`) and hides it in `.git/info/exclude` (`.gitignore` untouched) |
| `racrail scan [path] [--tool ...]` | *Agent-automated:* runs Tier 1 security scanners (`Semgrep`, `CodeQL` in `/tmp/`, `OSV-Scanner`, `Gitleaks`) |
| `racrail check <slug> [--stage spec\|tasks\|audit]` | *Agent-automated:* runs the Case D traceability gate against the external workspace or repo `docs/features/<slug>` |
| `racrail prompt [--cat] <name>` | *Agent-automated:* prints path or contents of packaged review/planning prompts |

## Harness Discovery and Precedence

### 1. Antigravity, Codex CLI, Gemini CLI, and Cursor

`racrail attach` symlinks packaged skills into `.agents/skills` (without overwriting existing repo skills) and hides the links in `.git/info/exclude`. In `remote-first` mode (default), the target repository's own rules and conventions always take precedence on conflicts.

### 2. Claude Code

`racrail attach` symlinks `.claude/skills` and writes a private `CLAUDE.local.md` hidden in `.git/info/exclude`. You can also launch `racrail claude` to mount the packaged plugin and rules externally via `--plugin-dir` and `--append-system-prompt-file`, exporting `RACRAIL_WORKSPACE` for Case D docs.

### 3. Clean Removal

Running `racrail detach` inside an attached repository removes every injected symlink, the managed `CLAUDE.local.md`, and the `.git/info/exclude` block, leaving 0 leftover files.
