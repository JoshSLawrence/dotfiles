# Environment for PowerShell on Windows: the counterpart of ~/.exports.
#
# XDG_CONFIG_HOME is left unset on purpose. gh, Neovim and others would then
# look in ~/.config inside this shell and in AppData everywhere else.

foreach ($dir in @(
        "$HOME\.local\bin"
        "$HOME\.dotnet\tools"
        "$($env:KREW_ROOT ? $env:KREW_ROOT : "$HOME\.krew")\bin"
        "$env:LOCALAPPDATA\nvim-data\mason\bin"
    )) {
    if (($env:PATH -split ';') -notcontains $dir) { $env:PATH += ";$dir" }
}

$env:APP_ENV = 'development'
$env:ENVIRONMENT = 'development'
$env:EDITOR = 'nvim'

# pnpm
$env:PNPM_HOME = "$env:LOCALAPPDATA\pnpm"
if (($env:PATH -split ';') -notcontains "$env:PNPM_HOME\bin") {
    $env:PATH = "$env:PNPM_HOME\bin;$env:PATH"
}

# yazi needs `file` to detect file types, and Git for Windows ships it.
$gitFile = "$env:ProgramFiles\Git\usr\bin\file.exe"
if (Test-Path -LiteralPath $gitFile) { $env:YAZI_FILE_ONE = $gitFile }

# Machine-local exports, not tracked.
if (Test-Path -LiteralPath "$HOME/.exports_ignored.ps1") {
    . "$HOME/.exports_ignored.ps1"
}
