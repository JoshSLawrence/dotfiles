# Welcome

[![CI][ci-badge]][ci-workflow]

[ci-workflow]:
  https://github.com/JoshSLawrence/dotfiles/actions/workflows/ci.yml
[ci-badge]:
  https://github.com/JoshSLawrence/dotfiles/actions/workflows/ci.yml/badge.svg

Welcome to my dotfiles repo!

This repo is a massive WIP

The dotfiles are managed with [chezmoi](https://www.chezmoi.io) in symlink
mode: each managed file in `$HOME` is a symlink into this repo, so editing
`~/.zshrc` edits the repo copy. Commit and push from this repo as usual.

## Layout

`.chezmoiroot` points chezmoi at `home/`, which mirrors `$HOME` using
chezmoi's names: `home/dot_zshrc` becomes `~/.zshrc` and
`home/dot_config/k9s` becomes `~/.config/k9s`.

```text
.
├── .chezmoiroot
├── .github                     CI workflow
├── .gitignore
├── .markdownlint-cli2.jsonc
├── .mise                       npm lock for markdownlint
├── .shellcheckrc
├── home
│   ├── .chezmoi.toml.tmpl      questions asked once per machine
│   ├── .chezmoiexternal.toml   nvim
│   ├── .chezmoiignore          paths left alone on purpose
│   ├── .chezmoiscripts         package and tool installs
│   ├── .chezmoitemplates       logging shared by the scripts
│   ├── AppData                 Windows only: links to dot_config files
│   ├── dot_aliases
│   ├── dot_claude
│   ├── dot_config
│   ├── dot_exports
│   └── dot_zshrc
├── mise-tasks                  lint and test tasks
├── mise.lock
├── mise.toml                   dev tools and tasks
└── README.md
```

## Install on a new machine

Supported platforms are macOS, Linux (Ubuntu), WSL (Ubuntu) and Windows 11.

### macOS, Linux and WSL

On macOS, install [Homebrew](https://brew.sh) first.

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" \
  init --apply --source "$HOME/source/github/dotfiles" JoshSLawrence
```

This installs chezmoi to `~/.local/bin`, clones this repo to
`~/source/github/dotfiles`, asks the questions below, links the dotfiles and
runs the install scripts. Open a new shell when it finishes. mise then keeps
chezmoi up to date, so the `~/.local/bin` copy is only the bootstrap.

### Windows

1. Turn on Developer Mode, which lets chezmoi create symlinks without an
   administrator shell. This opens the setting:

   ```powershell
   start ms-settings:developers
   ```

2. Install Git and PowerShell 7:

   ```powershell
   winget install --exact --id Git.Git
   winget install --exact --id Microsoft.PowerShell
   ```

3. In a new PowerShell 7 window, not as administrator:

   ```powershell
   $install = [scriptblock]::Create((irm https://get.chezmoi.io/ps1))
   & $install -b ~/.local/bin -- init --apply `
     --source "$HOME/source/github/dotfiles" JoshSLawrence
   ```

This does the same as the command above. Windows asks for permission while
winget installs some of the packages. chezmoi asks before it replaces a config
file that already exists. See [Windows notes](#windows-notes) for what differs.

### Setup questions

To do it in steps, run `chezmoi init` before `chezmoi apply`: the templates
need the config that `init` generates.

Each question is asked once per machine. The answers stay in
`~/.config/chezmoi/chezmoi.toml`, never in this repo. To change one, delete
its key from that file and run `chezmoi init`.

| Question                             | Asked on      | Default        |
| ------------------------------------ | ------------- | -------------- |
| Does this machine have a desktop?    | Linux         | if display set |
| Git `user.name` and `user.email`     | all           | empty: not set |
| Use Git Credential Manager (Windows) | WSL           | no             |
| Separate Azure DevOps credentials    | Windows, WSL* | no             |

\* On WSL, only with Git Credential Manager.

### GitHub token for mise

mise reads a GitHub token from `gh` (`credential_command` in
`home/dot_config/mise/conf.d`), so its GitHub API calls are not
rate limited and no token sits in an environment variable. Run `gh auth login`
once per machine; new shells warn when `gh` is missing or logged out.

### Tool versions

`home/dot_config/mise/mise.lock` pins the exact version of every tool in
`config.toml`, `"latest"` included, with checksums for Linux (x64 and arm64),
macOS (arm64) and Windows (x64). Every machine installs the same versions.
The dependency locks of npm and pypi tools sit beside it in `.mise/locks`,
which chezmoi links into place as a whole directory.

Upgrade on any machine, then commit the lock with any new `.mise/locks`
entries:

```bash
mise run mise:upgrade
git -C ~/source/github/dotfiles add home/dot_config/mise
```

`mise:upgrade` is a global task in `config.toml`, so it runs from any
directory. It updates mise itself, runs `mise upgrade --global`, then
`mise lock --global` to fill in checksums for the other platforms.

Other machines pick the versions up with `chezmoi update`, which reruns
`mise install` when the lock changes. A tool missing on one platform is
limited with `os = [...]` in `config.toml`, so `mise install` skips it there.

### Global packages

Packages installed with `npm install -g` or `pip install` live inside one node
or Python version and disappear when mise upgrades it. Commands from npm or
pypi go in `config.toml` instead (`"npm:gitignore" = "latest"`), where mise
installs and locks them apart from the runtime. Python libraries for scripts
go in `home/dot_default-python-packages`, which mise installs into every new
Python version. To add one to the version already installed:

```bash
python -m pip install -r ~/.default-python-packages
```

### .NET

mise owns `dotnet`. A machine set up with the old `setup.sh` has the SDK in
`~/.dotnet`. After `chezmoi apply`, open a new shell and run this once there:

```bash
mise uninstall dotnet --all && env -u DOTNET_ROOT mise install
```

Use a new shell because one opened before the switch still exports
`DOTNET_ROOT=~/.dotnet`, and mise would reinstall into that folder.

mise installs into `$DOTNET_ROOT` when it is set, so installs made while the
old `DOTNET_ROOT=$HOME/.dotnet` was exported live in `~/.dotnet`. This repo no
longer sets it. `~/.dotnet/tools` stays on `PATH` for `dotnet tool install -g`.

## Day to day

Edits to tracked files need no command: the file in `$HOME` is the repo
file.

| To                             | Run                                   |
| ------------------------------ | ------------------------------------- |
| Pull from GitHub and apply     | `chezmoi update`                      |
| Apply local repo changes       | `chezmoi apply`                       |
| List untracked config          | `chezmoi unmanaged ~/.config`         |
| Track a new file or directory  | `chezmoi add <path> && chezmoi apply` |
| See what differs from the repo | `chezmoi status`                      |
| Update nvim                    | `chezmoi apply --refresh-externals`   |

To stop `chezmoi unmanaged` from listing something you don't want to track,
add it to `home/.chezmoiignore`.

Some apps keep tokens next to their config (`gh` is one). Never `chezmoi add`
a whole directory of such an app: add single files, and run `git diff` before
committing.

`~/.config/nvim` is a clone of
[JoshSLawrence/nvim](https://github.com/JoshSLawrence/nvim): commit and push
from there. A new clone uses the https URL; to push over SSH, run:

```bash
git -C ~/.config/nvim remote set-url --push origin \
  git@github.com:JoshSLawrence/nvim.git
```

`~/.exports_ignored` is sourced by `~/.exports` if it exists. Put
machine-local exports there; it is not tracked. It loads into every shell, so
don't put `MISE_GITHUB_TOKEN` in it (that overrides the `gh`-based
`credential_command`) or broad cloud credentials (prefer a per-project mise
env).

## What each platform gets

The install scripts in `home/.chezmoiscripts` run after the dotfiles are
linked, so a failed install never blocks the links. Package and mise installs
run again when their list changes.

| Step                               | macOS | Linux   | WSL | Windows  |
| ---------------------------------- | ----- | ------- | --- | -------- |
| OS packages                        | brew  | apt     | apt | winget   |
| X11 clipboard and session packages | no    | desktop | no  | no       |
| JetBrains Mono Nerd Font           | cask  | desktop | no  | winget   |
| mise, then the tools in its config | yes   | yes     | yes | yes      |
| zsh as the login shell             | no    | yes     | yes | no       |
| PowerShell profile                 | no    | no      | no  | yes      |
| Git identity (if given at init)    | yes   | yes     | yes | yes      |
| Git Credential Manager             | no    | no      | opt | with Git |

Every dotfile is linked on macOS, Linux and WSL, except Ghostty's config, which
is skipped where there is no desktop (WSL, or Linux without one), and the
Windows-only files.

### Windows notes

PowerShell 7 is the shell. `home/dot_config/powershell` mirrors the zsh setup:

| zsh                 | PowerShell                          |
| ------------------- | ----------------------------------- |
| `~/.zshrc`          | `~/.config/powershell/profile.ps1`  |
| `~/.exports`        | `~/.config/powershell/exports.ps1`  |
| `~/.aliases`        | `~/.config/powershell/aliases.ps1`  |
| `~/.exports_ignored`| `~/.exports_ignored.ps1`            |
| `theme-detect.sh`   | `theme-detect.ps1`                  |

A change to an alias or export usually belongs in both columns.

- `$PROFILE` stays a normal file, because OneDrive often moves and syncs it. The
  install adds one line to it that loads `profile.ps1`.
- Neovim, herdr and Rex look in `AppData` on Windows, so nvim is cloned to
  `~/AppData/Local/nvim` and the other two are linked under
  `~/AppData/Roaming`.
- winget installs the AWS CLI, Azure CLI, Tailscale and PowerShell, which mise
  handles elsewhere.
- Not on Windows: Ghostty, btop, pipx and `fortune` (the cow tells the date).
  Windows Terminal's settings are not tracked.
- Neovim's Treesitter needs a C compiler, which is not installed for you.
  Visual Studio with the C++ workload has one.

## Theming (automatic light/dark)

The terminal follows the OS light/dark setting. Dark uses Tokyonight (with
Catppuccin Mocha where no Tokyonight variant exists); light uses Tokyonight Day
for Ghostty/Neovim and Catppuccin Latte everywhere else.

Ghostty follows the OS appearance natively. herdr and Neovim follow the
terminal and switch live: the terminal reports light/dark flips via OSC 2031,
so a terminal pinned to dark (e.g. Rex) keeps them dark. Tools that can only
read their theme at startup pick it from `~/.config/theme/theme-detect.sh` when
a shell starts. That detector asks the terminal first (the color-scheme report,
`CSI ? 996 n`, then the background colour, OSC 11), so a terminal pinned to
dark on a light OS gets dark tools. If the terminal doesn't answer, it falls
back to the OS: macOS (`AppleInterfaceStyle`), WSL (the Windows registry), and
Linux desktops (`gsettings`). On Windows, `theme-detect.ps1` does the same with
the registry as the fallback. No background daemon is involved.

In Rex, `prefix d` pins the terminal to dark and `prefix a` follows the OS again
(Settings > Interface > Appearance > Color scheme). Open a new shell afterwards
for the startup-only tools to pick it up.

How each tool reacts:

| Tool       | Dark              | Light             | Updates          |
| ---------- | ----------------- | ----------------- | ---------------- |
| Ghostty    | TokyoNight Night  | TokyoNight Day    | live (native)    |
| Neovim     | tokyonight-night  | tokyonight-day    | live (native)    |
| herdr      | tokyo-night       | catppuccin-latte  | live (native)    |
| oh-my-posh | tokyonight-night  | Catppuccin Latte  | next shell       |
| lazygit    | Tokyonight        | Catppuccin Latte  | next launch      |
| btop       | Tokyo Night       | Catppuccin Latte  | next launch      |
| k9s        | Catppuccin Mocha  | Catppuccin Latte  | next launch      |

Ghostty and btop do not apply on Windows.

Use the `theme` command to override the shell-driven tools (prompt, lazygit,
btop, k9s): `theme light`, `theme dark`, `theme auto` (follow the terminal or
OS again), or `theme status`. Ghostty, Neovim, and herdr ignore the override.

Herdr: only `~/.config/herdr/config.toml` is tracked. The rest of
`~/.config/herdr` (sessions, sockets, logs) is a normal local directory,
listed in `home/.chezmoiignore`.

Rex: `~/.config/rex/init.lua` holds keybindings that mirror the herdr
config. They use the same `ctrl+space` prefix, so moving between the two
feels the same.

## Development

The dev tools and checks live in `mise.toml` at the repo root, outside `home/`
so chezmoi never manages them. CI runs the same tasks.

```bash
mise trust
mise run lint
mise run test
```

`lint` checks the shell files, renders the install scripts for six machine
types, lints markdown and lints the workflow. `test` applies the dotfiles into
a throwaway home directory and checks the result; it clones nvim, so it needs
network access. Neither touches your real `$HOME`. Both run on Windows too,
where `test` needs Developer Mode.

Commit authors must be on the allowlist: my personal and GitHub noreply
identities, plus the GitHub Actions and Dependabot bots. The list is in
`mise-tasks/check/commit-email`. CI fails a pull request otherwise
(`mise run check:commit-email <base> <head>` runs the same check locally). To
fix a branch, set `user.email` for this repo and run:

```bash
git rebase --exec 'git commit --amend --no-edit --reset-author' origin/main
```

## Agent instructions

`home/dot_claude/CLAUDE.md` holds global agent instructions and becomes
`~/.claude/CLAUDE.md`. The rest of `~/.claude` (sessions, history,
credentials, caches) stays local and untracked. OpenCode's
`~/.config/opencode/AGENTS.md` is a symlink to `../../.claude/CLAUDE.md`
(from `home/dot_config/opencode/symlink_AGENTS.md`), so both tools share one
copy.

## Symlink mode notes

- `theme-detect.sh` is linked like any other file and runs because the repo
  stores it as executable (git mode `100755`). Keep that bit if you replace
  the file. chezmoi's `executable_` prefix would copy it instead of linking
  it.
- Some apps save config by writing a new file over the old one, which
  replaces the symlink with a plain file. `chezmoi status` then shows the
  file as `MM`. To keep the app's change, run
  `chezmoi add <file> && chezmoi apply <file>`. To throw it away, run
  `chezmoi apply --force <file>`.
- `chezmoi forget <file>` deletes the repo copy, which leaves a broken
  symlink in `$HOME`. To stop tracking a file but keep it, turn the symlink
  back into a plain file first:
  `cp <file> <file>.tmp && mv <file>.tmp <file> && chezmoi forget <file>`.
- Removing or renaming a file in the repo likewise leaves a dead link in
  `$HOME`. Find them with the command below (it only matches links into
  this repo), and delete the ones you no longer want with `rm`.

  ```bash
  find ~ -maxdepth 4 -type l -lname "$HOME/source/github/dotfiles/*" \
    ! -exec test -e {} \; -print
  ```
