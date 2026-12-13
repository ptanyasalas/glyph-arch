#!/usr/bin/env bash
# hyprbars button actions.
# Keeping the dispatch strings in a script avoids the plugin's window-rule
# parser treating braces in the Lua expressions as rule payloads.
set -euo pipefail

action="${1:-}"

case "$action" in
    close)
        hyprctl dispatch 'hl.dsp.window.close()'
        ;;
    maximize)
        hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'
        ;;
    minimize)
        # Hyprland has no native minimise; park the window on a special
        # workspace and bind Super + Shift + M to bring it back.
        hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })'
        ;;
    *)
        printf 'usage: %s close|maximize|minimize\n' "$0" >&2
        exit 2
        ;;
esac
