# Contributing to the dotfiles

See the [quick start](README.md) to install the dotfiles or the
[usage guide](docs/usage.md) to customize one machine.

## Where to make changes

[.chezmoiroot](.chezmoiroot) points chezmoi at [home/](home/). Files outside
that directory stay in the checkout. Inside it, `dot_zshrc` becomes
`~/.zshrc` and `dot_config/k9s` becomes `~/.config/k9s`.

- Put setup questions in [the config template](home/.chezmoi.toml.tmpl).
  Keep personal values out of this public repo.
- Add platform exclusions and local state to
  [the ignore list](home/.chezmoiignore). This also hides those paths from
  `chezmoi unmanaged`.
- Edit [install scripts](home/.chezmoiscripts/) for OS packages and setup.
  Shared logging lives in [the templates](home/.chezmoitemplates/).
  Update the [script checks](mise-tasks/lint/scripts) if the run order or
  platform coverage changes.
- Keep shell changes in sync across zsh and PowerShell where applicable.

| zsh under `home/`                  | PowerShell under `home/dot_config/` |
| ---------------------------------- | ----------------------------------- |
| `dot_zshrc`                        | `powershell/profile.ps1`            |
| `dot_aliases`                      | `powershell/aliases.ps1`            |
| `dot_exports`                      | `powershell/exports.ps1`            |
| `dot_config/theme/theme-detect.sh` | `theme/theme-detect.ps1`            |

Keep `theme-detect.sh` executable in Git (mode `100755`). The chezmoi
`executable_` prefix would make a copy instead of a symlink.

## Track a new file

Run `chezmoi unmanaged ~/.config` to find candidates. Add individual files
with `chezmoi add <path>`, then run `chezmoi apply` to link them. Apps such as
`gh` store credentials next to config. Review `git status` and the staged diff
for secrets before committing.

The [Neovim config](https://github.com/JoshSLawrence/nvim) is a separate
checkout managed by [chezmoi externals](home/.chezmoiexternal.toml). Commit
changes there. To push over SSH, run this from that checkout.

```sh
git remote set-url --push origin git@github.com:JoshSLawrence/nvim.git
```

## Update tools

The [global mise config](home/dot_config/mise/config.toml) defines the tools
installed on each machine. Use `os` to limit tools to supported platforms.
The [root mise config](mise.toml) only defines development tools and checks
for this repo.

Put npm and Python commands in the global config, for example
`"npm:gitignore" = "latest"`. Global installs tied to a Node or Python version
disappear when you change runtimes. Add Python libraries to
[the default packages](home/dot_default-python-packages) for future Python
installs. To install them into the current version, run
`python -m pip install -r ~/.default-python-packages`.

To upgrade the global tools, run the following from the repo root.

```sh
mise run mise:upgrade
git status --short home/dot_config/mise
```

The task updates mise, upgrades global tools and refreshes checksums for
Linux x64 and arm64, macOS arm64 and Windows x64. Commit `mise.lock` and
any changes under `.mise/locks/` together in `home/dot_config/mise/`.
chezmoi links that lock directory as a unit. Other machines pick up the new
versions on `chezmoi update`.

## Run checks

From the repo root with [mise](https://mise.jdx.dev/) installed, run the
same checks as [CI](.github/workflows/ci.yml).

```sh
mise trust
mise run lint
mise run test
```

Lint checks shell files, Markdown and the workflow. It renders the install
scripts for macOS, desktop and headless Linux, two WSL setups and Windows.
The apply test uses a temporary home and skips install scripts. It needs
network access to clone Neovim and Developer Mode on Windows for symlinks.

## Check commit authors

Pull requests only pass CI for authors on the
[email allowlist](mise-tasks/check/commit-email). Check your branch with
`mise run check:commit-email origin/main HEAD`.

If you used the wrong identity on your own unpublished commits, set
`user.email` for this repo, then rewrite those commits with the correct
identity.

```sh
git rebase --exec 'git commit --amend --no-edit --reset-author' origin/main
```
