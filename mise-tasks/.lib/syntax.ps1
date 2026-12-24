# Parses each file given and exits 1 when any has a syntax error. Used by
# ps_syntax in powershell.sh.
$failed = $false
foreach ($file in $args) {
    $errors = $null
    $path = (Resolve-Path -LiteralPath $file -ErrorAction Stop).Path
    $null = [Management.Automation.Language.Parser]::ParseFile($path, [ref] $null, [ref] $errors)
    foreach ($e in $errors) {
        $failed = $true
        [Console]::Error.WriteLine("${file}:$($e.Extent.StartLineNumber): $($e.Message)")
    }
}
exit [int] $failed
