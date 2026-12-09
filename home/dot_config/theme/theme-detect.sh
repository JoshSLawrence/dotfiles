#!/usr/bin/env bash
#
# theme-detect.sh - Print the terminal's appearance as "light" or "dark".
#
# Checks, in order:
#   1. A manual override (see the `theme` function in .aliases).
#   2. The terminal itself, so a terminal pinned to dark (e.g. Rex's Color
#      scheme set to Dark) wins over a light OS. See query_terminal below.
#   3. The OS appearance, on the platforms this dotfiles repo targets:
#      - macOS      : reads AppleInterfaceStyle
#      - WSL        : reads the Windows apps theme from the registry
#      - Linux (DE) : reads the GNOME/freedesktop color-scheme
#
# Falls back to "dark" when the appearance cannot be determined, matching the
# repo's default look. Set THEME_NO_TERMINAL_QUERY=1 to skip step 2.

set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/theme"
override_file="$state_dir/override"

# Manual override wins over OS detection.
if [[ -f "$override_file" ]]; then
    override="$(cat "$override_file" 2>/dev/null || true)"
    case "$override" in
        light | dark)
            printf '%s\n' "$override"
            exit 0
            ;;
    esac
fi

# Ask the terminal which appearance it is showing. Rex, Ghostty, kitty and
# others answer the color-scheme report request (CSI ? 996 n) with
# CSI ? 997 ; 1 n (dark) or CSI ? 997 ; 2 n (light). OSC 11 (report the
# background colour) covers terminals that only report colours. A final DA1
# request (CSI c) is answered by every terminal and marks the end of the
# replies, so a terminal that ignores the first two costs no timeout.
query_terminal() {
    [[ -z "${THEME_NO_TERMINAL_QUERY:-}" ]] || return 1
    # Needs a controlling terminal; command substitution still has one.
    (: </dev/tty) 2>/dev/null || return 1

    local saved reply=""
    saved="$(stty -g </dev/tty 2>/dev/null)" || return 1
    stty -echo -icanon </dev/tty 2>/dev/null || return 1
    printf '\033[?996n\033]11;?\033\\\033[c' >/dev/tty
    IFS= read -r -d c -t 1 reply </dev/tty || true
    stty "$saved" </dev/tty 2>/dev/null || true

    local scheme_re=$'\033\\[\\?997;([12])n'
    local bg_re='rgb:([0-9a-fA-F]+)/([0-9a-fA-F]+)/([0-9a-fA-F]+)'
    if [[ "$reply" =~ $scheme_re ]]; then
        [[ "${BASH_REMATCH[1]}" == 1 ]] && printf 'dark\n' || printf 'light\n'
        return 0
    fi
    if [[ "$reply" =~ $bg_re ]]; then
        # Scale each 1-4 digit hex component to 0-255, then use perceived
        # brightness (ITU-R BT.601 weights) to call it light or dark.
        local i hex rgb=()
        for i in 1 2 3; do
            hex="${BASH_REMATCH[i]}"
            rgb+=($(( 16#$hex * 255 / ((1 << (4 * ${#hex})) - 1) )))
        done
        if (( (299 * rgb[0] + 587 * rgb[1] + 114 * rgb[2]) / 1000 < 128 )); then
            printf 'dark\n'
        else
            printf 'light\n'
        fi
        return 0
    fi
    return 1
}

query_terminal && exit 0

is_wsl() {
    [[ -n "${WSL_DISTRO_NAME:-}" ]] && return 0
    grep -qiE 'microsoft|wsl' /proc/version 2>/dev/null
}

case "$(uname -s)" in
    Darwin)
        # AppleInterfaceStyle is "Dark" in dark mode and absent in light mode.
        if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == "Dark" ]]; then
            printf 'dark\n'
        else
            printf 'light\n'
        fi
        ;;
    Linux)
        if is_wsl; then
            # AppsUseLightTheme: 0x0 = dark, 0x1 = light.
            reg_path='HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
            value="$(reg.exe query "$reg_path" /v AppsUseLightTheme 2>/dev/null \
                | tr -d '\r' | awk '/AppsUseLightTheme/ {print $NF}')"
            if [[ "$value" == "0x0" ]]; then
                printf 'dark\n'
            else
                printf 'light\n'
            fi
        else
            scheme=""
            if command -v gsettings >/dev/null 2>&1; then
                scheme="$(gsettings get org.gnome.desktop.interface color-scheme \
                    2>/dev/null | tr -d "'")"
            fi
            case "$scheme" in
                *prefer-dark*) printf 'dark\n' ;;
                *prefer-light*) printf 'light\n' ;;
                *) printf 'dark\n' ;;
            esac
        fi
        ;;
    *)
        printf 'dark\n'
        ;;
esac
