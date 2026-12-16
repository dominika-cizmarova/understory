#!/bin/bash
# A small Claude Code status line for people who don't have one yet:
# the wave first, then the model and how much context is left.
input=$(cat)
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

wave="$(bash "$dir/wave-segment.sh")"
model=$(echo "$input" | jq -r '.model.display_name // empty')
left=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')

line="$wave"
[ -n "$model" ] && line="${line:+$line \033[2m|\033[0m }$model"
[ -n "$left" ] && line="$line \033[2m|\033[0m $(printf '%.0f' "$left")% context left"
printf "%b\n" "$line"
