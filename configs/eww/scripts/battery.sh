#!/usr/bin/env bash
# Battery telemetry for the Lucent desktop widgets.
# Usage: battery.sh percent|status|detail|dots
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
mode="${1:-percent}"

shopt -s nullglob
batteries=(/sys/class/power_supply/BAT*)
shopt -u nullglob

if [ "${#batteries[@]}" -eq 0 ]; then
    case "$mode" in
        percent) printf '100' ;;
        status) printf 'AC' ;;
        detail) printf 'AC POWER · NO BATTERY' ;;
        dots) exec "$SCRIPT_DIR/dots.sh" 0 20 ;;
        *) printf 'AC' ;;
    esac
    exit 0
fi

capacity="$(cat "${batteries[0]}/capacity" 2>/dev/null || printf '0')"
status="$(cat "${batteries[0]}/status" 2>/dev/null || printf 'Unknown')"

case "$mode" in
    percent) printf '%s' "$capacity" ;;
    status) printf '%s' "$status" ;;
    detail) printf '%s%% · %s' "$capacity" "$status" ;;
    dots) exec "$SCRIPT_DIR/dots.sh" "$capacity" 20 ;;
    *) printf '%s' "$capacity" ;;
esac
