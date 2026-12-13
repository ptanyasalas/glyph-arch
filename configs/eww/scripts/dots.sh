#!/usr/bin/env bash
# Render a dot-matrix meter as Pango markup for eww.
# Usage: dots.sh <percent> [count]
set -euo pipefail

value="${1:-0}"
count="${2:-20}"

# Keep the command safe when a poll returns a placeholder or an empty string.
if ! [[ "$value" =~ ^[0-9]+$ ]]; then
    value=0
fi
if ! [[ "$count" =~ ^[0-9]+$ ]] || [ "$count" -lt 1 ]; then
    count=20
fi

[ "$value" -gt 100 ] && value=100
filled=$(( value * count / 100 ))

printf '<span color="#FFFFFF">'
for ((i = 0; i < filled; i++)); do
    printf '●'
done
printf '</span><span color="#3A3A3C">'
for ((i = filled; i < count; i++)); do
    printf '●'
done
printf '</span>'
