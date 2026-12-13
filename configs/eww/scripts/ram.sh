#!/usr/bin/env bash
# Memory telemetry for the Lucent desktop widgets.
# Usage: ram.sh percent|detail|dots
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
mode="${1:-percent}"

read -r total used available <<<"$(free -m | awk '/^Mem:/ {print $2, $3, $7}')"

if [ -z "${total:-}" ] || [ "$total" -eq 0 ]; then
    case "$mode" in
        percent) printf '0' ;;
        detail) printf 'UNAVAILABLE' ;;
        dots) exec "$SCRIPT_DIR/dots.sh" 0 20 ;;
        *) printf '0' ;;
    esac
    exit 0
fi

percent=$(( used * 100 / total ))

case "$mode" in
    percent) printf '%s' "$percent" ;;
    detail) printf '%s / %s MB · %s MB FREE' "$used" "$total" "$available" ;;
    dots) exec "$SCRIPT_DIR/dots.sh" "$percent" 20 ;;
    *) printf '%s' "$percent" ;;
esac
