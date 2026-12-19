<!-- *Note for AI Agents: Read AGENTS.md first before reading this or any other MD files* -->

# Linux Package and Zero-Touch Usage

Install `racflow` once as a Linux package and run every capability across any repository (your own projects, team repos, or open-source forks) with **0 tracked files and 0 untracked clutter** inside target repositories.

## Package Installation

### 1. Rootless User Install (Any Linux Distro)

```bash
make install PREFIX="$HOME/.local"
racflow install --all
racflow doctor
```

### 2. System-Wide Install

```bash
sudo make install PREFIX=/usr
racflow install --all
```

### 3. Arch Linux (`PKGBUILD`)

```bash
cd packaging
makepkg -si
racflow install --all
```

### 4. Debian, RPM, and Portable Tarball (`make dist`)

```bash
make dist
# Outputs to dist/:
#   racflow-2.1.0-linux-any.tar.gz (always)
#   racflow_2.1.0_all.deb / .rpm   (when nfpm or dpkg-deb is installed)
```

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
| `racflow attach [--mode repo-first\|racflow-first] [--preset <p>]` | Attaches `racflow` to this repo only (live symlinks + `CLAUDE.local.md` hidden in `.git/info/exclude`, 0 git noise) |
| `racflow detach [--purge]` | Cleanly removes all injected links, `CLAUDE.local.md`, and `.git/info/exclude` block (0 leftover files) |
| `racflow status [--all]` | Shows attached/detached state, active mode, preset, and workspace (`--all` lists all attached repos) |
| `racflow install [--all\|--antigravity\|--claude\|--agents-global]` | Optional: registers packaged skills globally across all repos at user scope |
| `racflow uninstall [--all]` | Cleanly removes user-scope registrations |
| `racflow doctor` | Verifies `RACFLOW_HOME`, skill count, plugin, rules, and installed verification tools |
| `racflow workspace [path\|init <slug>\|list]` | Resolves or scaffolds Case D feature folders in `~/.local/state/racflow/workspaces/<repo-id>/features/<slug>/` |
| `racflow mode [repo-first\|racflow-first\|get\|clear] [--global]` | Controls style precedence (`repo-first` default: current codebase style always precedes `racflow`) |
| `racflow preset [list\|set <name>\|get\|show\|clear]` | Binds a stack preset (`nextjs-shadcn`, `flutter-mvvm`, `python-kedro-ml`, `react-vite-ts`) externally in `profile.json` |
| `racflow index [--unindex] [repo]` | Initializes/syncs CodeGraph (`.codegraph/`) and hides it in `.git/info/exclude` (`.gitignore` untouched) |
| `racflow scan [path] [--tool ...]` | Runs Tier 1 security scanners (`Semgrep`, `CodeQL` in `/tmp/`, `OSV-Scanner`, `Gitleaks`) |
| `racflow check <slug> [--stage spec\|tasks\|audit]` | Runs the Case D traceability gate against the external workspace or repo `docs/features/<slug>` |
| `racflow claude [args...]` | Launches Claude Code with `--plugin-dir` and `--append-system-prompt-file` mounted externally |
| `racflow prompt [--cat] <name>` | Prints path or contents of packaged review/planning prompts |
| `racflow init [args...]` | Optional: stamps template files into your own personal repository |

## Harness Precedence and Removal

### 1. Antigravity

`racflow install --antigravity` registers the packaged `skills/` directory in `~/.gemini/config/skills.json`. Because Antigravity resolves **Workspace > Global**, an upstream repository's own rules and skills always take precedence on conflicts.

### 2. Claude Code

Run `racflow claude` (or the installed `claude-rw` wrapper) from any repository. It mounts the packaged plugin and universal rules externally via `--plugin-dir` and `--append-system-prompt-file`, exporting `RACFLOW_WORKSPACE` for Case D docs.

### 3. Codex CLI, Gemini CLI, and Cursor

`racflow install --agents-global` symlinks packaged skills into `~/.agents/skills/`. Running `racflow uninstall --all` removes only symlinks owned by `racflow` and leaves every other user skill untouched.
