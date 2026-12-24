# Color-coded logging shared by the Windows run_ scripts, matching logging.sh.
# The argument passed to this template names the script.
function Write-LogInfo([string] $Message) { Write-Host "`e[0;32m[INFO]`e[0m  {{ . }}: $Message" }
function Write-LogWarn([string] $Message) { Write-Host "`e[0;33m[WARN]`e[0m  {{ . }}: $Message" }
function Write-LogError([string] $Message) { Write-Host "`e[0;31m[ERROR]`e[0m {{ . }}: $Message" }
