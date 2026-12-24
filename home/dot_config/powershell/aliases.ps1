# Aliases and functions for PowerShell on Windows: the counterpart of
# ~/.aliases. Plain renames use Set-Alias, not a function, because PowerShell
# drops a bare `--` passed to a function (`k exec pod -- sh`).

Set-Alias vim nvim
Set-Alias tf tofu
Set-Alias python3 python
Set-Alias py python
Set-Alias lg lazygit
Set-Alias kubectl kubecolor
Set-Alias kube kubecolor
Set-Alias k kubecolor
Set-Alias m minikube
Set-Alias oc opencode
Set-Alias space spacectl
Set-Alias tfdocs terraform-docs
Set-Alias ff fastfetch
Set-Alias c claude

function ll { Get-ChildItem @args }
function la { Get-ChildItem -Force @args }
function newvenv { python -m venv .venv }
function activate { . ./.venv/Scripts/Activate.ps1 }
function gat { & "$HOME/source/github/snippets/GetEntraAccessToken.ps1" @args }
function myip { Invoke-RestMethod https://ipinfo.io/ip }
function bbox { kubecolor run -it --rm busybox --image=busybox --restart=Never '--' sh }
function pcra { pre-commit run --all @args }
function cctofu { cookiecutter gh:JoshSLawrence/cookiecutter --directory=templates/opentofu @args }

# azp: run the next-generation Azure CLI preview through mise without putting
# it on PATH; ~/.aliases explains why. mise installs it on first use, and
# `azp-upgrade` fetches a newer release.
function Get-AzpTool {
    $arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLower()
    "github:Azure/azclips[asset_pattern=azcli-[0-9]*-win-$arch.zip]"
}
function azp { & "$HOME/.local/bin/mise.exe" x (Get-AzpTool) '--' az @args }
function azp-upgrade { & "$HOME/.local/bin/mise.exe" install "$(Get-AzpTool)@latest" }

# kc: pick a kubeconfig from ~/.kube/configs. "None" points KUBECONFIG at the
# null device so no context is loaded (unsetting it would fall back to
# ~/.kube/config). Cancelling keeps the current config, or None if unset.
function kc {
    $dir = "$HOME/.kube/configs"
    $null = New-Item -ItemType Directory -Path $dir -Force
    $config = @('None') + @(Get-ChildItem -LiteralPath $dir -File -Name) | fzf
    if ($config -eq 'None' -or (-not $config -and -not $env:KUBECONFIG)) {
        $env:KUBECONFIG = 'NUL'
    } elseif ($config) {
        $env:KUBECONFIG = Join-Path $dir $config
    }
}

function ocs {
    $session = opencode session list | fzf --header-lines=2
    if ($session) { opencode -s ($session.Trim() -split '\s+')[0] }
}

# k9s: launch with the catppuccin skin matching the terminal, picked through a
# runtime config dir so the tracked config.yaml stays clean.
function k9s {
    $stateHome = $env:XDG_STATE_HOME ? $env:XDG_STATE_HOME : "$HOME/.local/state"
    $dir = "$stateHome/theme/k9s"
    $mode = & "$HOME/.config/theme/theme-detect.ps1"
    $skin = $mode -eq 'light' ? 'catppuccin-latte-transparent' : 'catppuccin-mocha-transparent'
    $null = New-Item -ItemType Directory -Path "$dir/skins" -Force
    Copy-Item "$HOME/.config/k9s/skins/*.yaml" "$dir/skins" -Force
    (Get-Content "$HOME/.config/k9s/config.yaml") -replace '^(\s*skin:).*', "`$1 $skin" |
        Set-Content "$dir/config.yaml"

    $previous = $env:K9S_CONFIG_DIR
    $env:K9S_CONFIG_DIR = $dir
    try {
        & (Get-Command k9s -CommandType Application -TotalCount 1) @args
    } finally {
        $env:K9S_CONFIG_DIR = $previous
    }
}

# theme: inspect or pin the light/dark appearance for shell-driven tools
# (prompt, lazygit, k9s). Neovim and herdr follow the terminal and ignore it.
#   theme            show detected mode + any override
#   theme light|dark pin a mode; open a new shell for it to take effect
#   theme auto       clear the override and follow the terminal or OS again
function theme {
    param([ValidateSet('light', 'dark', 'auto', 'status')] [string] $Mode = 'status')

    $stateHome = $env:XDG_STATE_HOME ? $env:XDG_STATE_HOME : "$HOME/.local/state"
    $override = "$stateHome/theme/override"
    switch ($Mode) {
        'auto' {
            Remove-Item -LiteralPath $override -ErrorAction Ignore
            'Following the terminal/system appearance again (open a new shell).'
        }
        'status' {
            "detected: $(& "$HOME/.config/theme/theme-detect.ps1")"
            "override: $((Test-Path -LiteralPath $override) ? (Get-Content -LiteralPath $override) : 'none')"
        }
        default {
            $null = New-Item -ItemType Directory -Path (Split-Path $override) -Force
            Set-Content -LiteralPath $override -Value $Mode
            "Pinned to $Mode. Open a new shell for prompt/lazygit/etc to update."
        }
    }
}
