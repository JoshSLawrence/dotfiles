# PowerShell 7 profile for Windows: the counterpart of ~/.zshrc. $PROFILE
# loads this file; the 30-powershell-profile script adds that line.

# Scripts, agents and `pwsh -Command` load profiles too, and need none of this.
# -NoExit means a command followed by a prompt, as in the Visual Studio shells.
$cliArgs = [Environment]::GetCommandLineArgs()
if (-not ($cliArgs -match '^[-/]noe') -and
    ($cliArgs -match '^[-/](c|command|f|file|e|ec|encodedcommand|noni|noninteractive)$')) { return }

. "$PSScriptRoot/exports.ps1"
. "$PSScriptRoot/aliases.ps1"

# mise puts every other tool on PATH, so it comes first.
$miseExe = "$HOME\.local\bin\mise.exe"
if (-not (Test-Path -LiteralPath $miseExe)) {
    Write-Warning "mise not found at ${miseExe}: run 'chezmoi apply' to install it and the tools"
    return
}
& $miseExe activate pwsh | Out-String | Invoke-Expression

# mise gets its GitHub token from gh; .zshrc explains the check. Without
# GH_CONFIG_DIR or XDG_CONFIG_HOME, gh keeps its hosts file in AppData.
$ghDir = if ($env:GH_CONFIG_DIR) { $env:GH_CONFIG_DIR }
elseif ($env:XDG_CONFIG_HOME) { "$env:XDG_CONFIG_HOME\gh" }
else { "$env:APPDATA\GitHub CLI" }
if (-not (Get-Command gh -ErrorAction Ignore) -or
    -not (Test-Path -LiteralPath "$ghDir\hosts.yml") -or
    -not (Select-String -LiteralPath "$ghDir\hosts.yml" -Pattern '^github\.com:' -Quiet)) {
    Write-Warning "gh is missing or not logged in, so mise's GitHub requests are unauthenticated and may be rate limited: run 'gh auth login'"
}

# Tools that read their theme once at startup get it here. Neovim and herdr
# follow the terminal on their own.
$lazygitDir = "$HOME/.config/lazygit"
$ompDir = "$HOME/.config/oh-my-posh"
if ((& "$HOME/.config/theme/theme-detect.ps1") -eq 'light') {
    $ompTheme = "$ompDir/catppuccin_latte_custom.omp.json"
    $env:LG_CONFIG_FILE = "$lazygitDir/config.yml,$lazygitDir/windows.yml,$lazygitDir/theme-latte.yml"
    # kubecolor's default preset assumes a dark background.
    $env:KUBECOLOR_PRESET = 'light'
} else {
    $ompTheme = "$ompDir/tokyonight-night.omp.json"
    $env:LG_CONFIG_FILE = "$lazygitDir/config.yml,$lazygitDir/windows.yml,$lazygitDir/theme-tokyonight.yml"
}

# Skip a tool that is not installed yet instead of failing the whole profile.
if (Get-Command oh-my-posh -ErrorAction Ignore) {
    oh-my-posh init pwsh --config $ompTheme | Invoke-Expression
}
# zoxide wraps the prompt, so it comes after oh-my-posh.
if (Get-Command zoxide -ErrorAction Ignore) {
    zoxide init powershell | Out-String | Invoke-Expression
}
if (Get-Command kubectl.exe -ErrorAction Ignore) {
    kubectl.exe completion powershell | Out-String | Invoke-Expression
    Register-ArgumentCompleter -CommandName kubecolor, kubectl, kube, k -ScriptBlock ${__kubectlCompleterBlock}
}

# Something fun. There is no fortune for Windows, so the cow tells the date.
if (Get-Command cowsay -ErrorAction Ignore) { cowsay (Get-Date -Format D) }
