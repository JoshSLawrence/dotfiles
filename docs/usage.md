# Using the dotfiles

[Quick start](../README.md) · [Contributing](../CONTRIBUTING.md)

## Change setup answers

`chezmoi init` saves your answers in `~/.config/chezmoi/chezmoi.toml`.
To answer a question again, remove its key from that file, run
`chezmoi init`, then run `chezmoi apply`.

| Key                       | When asked                      | Default        |
| ------------------------- | ------------------------------- | -------------- |
| `hasGUI`                  | Native Linux                    | Detect display |
| `gitName`, `gitEmail`     | All platforms                   | Keep current   |
| `wslGitCredentialManager` | WSL                             | No             |
| `azureDevOpsUseHttpPath`  | Windows or WSL with GCM         | No             |

The WSL option uses Git Credential Manager (GCM) from Git for Windows. The Azure
DevOps option separates credentials by repository. The setup scripts only
set Git values. To undo a previous setting, edit your global Git config.

## Keep settings local

Use `~/.exports_ignored` for zsh or `~/.exports_ignored.ps1` for PowerShell.
These files load in every shell. Keep project credentials scoped to the
project. Setting `MISE_GITHUB_TOKEN` overrides the
[GitHub CLI integration](../home/dot_config/mise/conf.d/).

## GPG passphrase prompts

The [GPG agent config](../home/private_dot_gnupg/gpg-agent.conf) caches each
passphrase for up to 8 hours of inactivity or 12 hours total. This applies
to GnuPG across your account, including Git signing. While the passphrase
is cached, programs running as you can request signatures without a prompt.

chezmoi links only `gpg-agent.conf` in `~/.gnupg` on macOS, Linux and WSL
or `%APPDATA%\gnupg` on Windows. Keys and trust data stay local. If GnuPG
is already running, use `gpgconf --reload gpg-agent` to pick up changes
and clear cached passphrases.

## What gets installed

chezmoi links the files before installing packages. If a package install
fails, fix the reported problem and run `chezmoi apply` again. Changes to
package lists or the mise lockfile trigger another install on the next apply.

- **macOS** uses Homebrew for packages and JetBrains Mono Nerd Font.
- **Ubuntu** uses apt and switches the login shell to zsh. On desktops it
  also installs X11 clipboard and session packages and the Nerd Font.
  Log out and back in or run `exec zsh` to switch shells.
- **WSL** uses the Ubuntu setup without desktop packages. Set the font in
  your Windows terminal.
- **Windows** uses winget for packages including the font, AWS CLI, Azure
  CLI and Tailscale. Setup adds one line to `$PROFILE` to load
  `~/.config/powershell/profile.ps1`, so your profile can stay in OneDrive.
  herdr and Rex use links under `~/AppData/Roaming`. Ghostty, btop, pipx,
  fortune and Windows Terminal settings are outside the Windows setup.

Ghostty config applies on macOS and desktop Linux. On all platforms mise
installs the [tools for that platform](../home/dot_config/mise/config.toml).

## Update Neovim

Run `chezmoi apply --refresh-externals` to update the separate
[Neovim checkout](https://github.com/JoshSLawrence/nvim). It lives at
`~/AppData/Local/nvim` on Windows and `~/.config/nvim` elsewhere.
On Windows, install a C compiler for Treesitter, for example through the
Visual Studio C++ workload.

## Switch themes

Use `theme status` to check the detected appearance. Run `theme light` or
`theme dark` to pin the prompt, lazygit, btop and k9s. Run `theme auto` to
follow the terminal again. Open a new shell to refresh the prompt.

The detector asks the terminal for its color scheme, then its background
color. If neither is available, it checks the OS appearance using macOS
preferences, the Windows registry (including WSL) or Linux `gsettings`.

Ghostty follows the OS. Neovim and herdr follow the terminal's live color
scheme reports. All three ignore the shell override. In Rex, press
`Ctrl+Space` then `d` to pin dark mode or `a` to follow the OS again.
Rex and herdr share the same prefix.

| Tool       | Dark             | Light            | Updates     |
| ---------- | ---------------- | ---------------- | ----------- |
| Ghostty    | TokyoNight Night | TokyoNight Day   | Live        |
| Neovim     | TokyoNight Night | TokyoNight Day   | Live        |
| herdr      | Tokyo Night      | Catppuccin Latte | Live        |
| oh-my-posh | TokyoNight Night | Catppuccin Latte | Next shell  |
| lazygit    | TokyoNight       | Catppuccin Latte | Next shell  |
| btop       | Tokyo Night      | Catppuccin Latte | Next launch |
| k9s        | Catppuccin Mocha | Catppuccin Latte | Next launch |

## Repair symlinks

Some apps replace a symlink with a regular file when saving. If
`chezmoi status` shows `MM`, review the change with `chezmoi diff <file>`.

- To keep the app's changes, run `chezmoi add <file>` and then
  `chezmoi apply <file>`.
- To discard them, run `chezmoi apply --force <file>`.
- To stop tracking a file, replace the symlink with a regular copy first.
  Then run `chezmoi forget <file>`, which deletes the repo copy.

Renaming or deleting files in the repo can leave broken links. On macOS or
Linux, run this from the repo root and review the results before removing
any links.

```sh
find "$HOME" -maxdepth 4 -type l -lname "$PWD/*" ! -exec test -e {} \; -print
```

## Migrate .NET from the old installer

If you used the old `setup.sh`, the SDK may still be in `~/.dotnet`.
After applying the dotfiles, open a new zsh session and run this once to
reinstall the SDK under mise without the old `DOTNET_ROOT` setting.

```sh
mise uninstall dotnet --all && env -u DOTNET_ROOT mise install
```

`~/.dotnet/tools` stays on `PATH` for global .NET tools.
