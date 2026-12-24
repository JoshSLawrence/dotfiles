# theme-detect.ps1 - Print the terminal's appearance as "light" or "dark".
#
# The Windows counterpart of theme-detect.sh, with the same order of checks:
#   1. A manual override (see the `theme` function in aliases.ps1).
#   2. The terminal itself, so a dark terminal wins over a light OS.
#   3. The Windows apps theme from the registry.
#
# Falls back to "dark". Set THEME_NO_TERMINAL_QUERY=1 to skip step 2.

$stateHome = $env:XDG_STATE_HOME ? $env:XDG_STATE_HOME : "$HOME/.local/state"
$overrideFile = "$stateHome/theme/override"
if (Test-Path -LiteralPath $overrideFile) {
    $override = "$(Get-Content -LiteralPath $overrideFile -TotalCount 1)".Trim()
    if ($override -in 'light', 'dark') { return $override }
}

# Sends the same requests as theme-detect.sh, which explains them: the
# color-scheme report, the background colour, then DA1 to mark the end.
function Get-TerminalReply {
    if ($env:THEME_NO_TERMINAL_QUERY) { return '' }
    if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) { return '' }

    $reply = [Text.StringBuilder]::new()
    $timer = [Diagnostics.Stopwatch]::StartNew()
    [Console]::Write("`e[?996n`e]11;?`e\`e[c")
    while ($timer.ElapsedMilliseconds -lt 1000) {
        if (-not [Console]::KeyAvailable) {
            Start-Sleep -Milliseconds 5
            continue
        }
        $null = $reply.Append([Console]::ReadKey($true).KeyChar)
        # Only the DA1 reply ends in "c"; colours can contain one too.
        if ($reply.ToString() -match '\e\[\?[\d;]*c$') { break }
    }
    return $reply.ToString()
}

$reply = Get-TerminalReply
if ($reply -match '\e\[\?997;([12])n') {
    return $Matches[1] -eq '1' ? 'dark' : 'light'
}
if ($reply -match 'rgb:([0-9a-f]+)/([0-9a-f]+)/([0-9a-f]+)') {
    # Scale each 1-4 digit hex component to 0-255, then use perceived
    # brightness (ITU-R BT.601 weights) to call it light or dark.
    $r, $g, $b = $Matches[1, 2, 3] | ForEach-Object {
        [Convert]::ToInt32($_, 16) * 255 / ([Math]::Pow(16, $_.Length) - 1)
    }
    return (299 * $r + 587 * $g + 114 * $b) / 1000 -lt 128 ? 'dark' : 'light'
}

$personalize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$appsUseLight = Get-ItemPropertyValue -Path $personalize -Name AppsUseLightTheme -ErrorAction Ignore
return $appsUseLight -eq 1 ? 'light' : 'dark'
