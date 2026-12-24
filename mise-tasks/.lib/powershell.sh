#!/usr/bin/env bash
# Shared PowerShell syntax check for the lint tasks. Source it after common.sh;
# do not execute it (non-executable on purpose, see common.sh).

[[ -n "${_POWERSHELL_LIB_LOADED:-}" ]] && return 0
_POWERSHELL_LIB_LOADED=1

# ps_syntax FILE... -> 0 when every file parses. Warns and passes without pwsh,
# like the zsh check; the CI runners have it.
ps_syntax() {
  if ! command -v pwsh >/dev/null 2>&1; then
    log_warn "pwsh not installed; skipping. Install PowerShell 7 to check $*."
    return 0
  fi
  pwsh -NoLogo -NoProfile -File "$(project_root)/mise-tasks/.lib/syntax.ps1" "$@" || return 1
  log_ok "PowerShell syntax ok"
}
