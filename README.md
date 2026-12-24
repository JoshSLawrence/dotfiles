# Dotfiles

My zsh and PowerShell 7 setup for macOS, Ubuntu Linux (including WSL) and
Windows 11. [chezmoi](https://www.chezmoi.io/) links the dotfiles into your
home directory and runs [scripts](home/.chezmoiscripts/) to install packages,
mise and [development tools](home/dot_config/mise/config.toml).

## Before you start

- **macOS** needs Git and [Homebrew](https://brew.sh/).
- **Ubuntu and WSL** need Git, `curl` and `sudo` access.
- **Windows 11** needs winget. Use the first command below to open Settings
  and turn on Developer Mode for symlinks. Install Git and PowerShell 7 with
  the next two commands, then open PowerShell 7 as a regular user.

```powershell
Start-Process ms-settings:developers
winget install --exact --id Git.Git
winget install --exact --id Microsoft.PowerShell
```

## Clone and install

With [chezmoi installed](https://www.chezmoi.io/install/), run these commands
in the directory where you keep your repos. Use zsh, bash or PowerShell 7.

```sh
git clone https://github.com/JoshSLawrence/dotfiles.git
chezmoi init --source "$PWD/dotfiles" --apply
```

## Or install chezmoi and the dotfiles together

These commands download and run the chezmoi installer, then clone the repo
into `./dotfiles` and apply it. Pick the command for your shell.

### macOS, Ubuntu and WSL

<!-- markdownlint-disable MD013 -->

```sh
sh -c "$(curl -fsSL https://get.chezmoi.io)" -- -b "$HOME/.local/bin" init --apply --source "$PWD/dotfiles" JoshSLawrence
```

### Windows (PowerShell 7)

```powershell
& ([scriptblock]::Create((Invoke-RestMethod https://get.chezmoi.io/ps1))) -b "$HOME/.local/bin" -- init --apply --source "$PWD/dotfiles" JoshSLawrence
```

<!-- markdownlint-enable MD013 -->

## After setup

Open a new zsh or PowerShell 7 session and run `gh auth login` so mise can
authenticate with GitHub. Keep the clone in place. Editing a linked file
also edits the copy in the repo.

- `chezmoi update` pulls and applies the latest changes.
- `chezmoi apply` reapplies your local checkout.
- `chezmoi status` shows pending changes.

[Usage and troubleshooting](docs/usage.md) · [Contributing](CONTRIBUTING.md)
