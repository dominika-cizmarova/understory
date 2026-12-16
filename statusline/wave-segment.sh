#!/bin/bash
# 🌊 The wave, as one coloured piece of a Claude Code status line:
# "🍵 home", "🕯 low", "✨ flow", or any stage in waves.json.
# Prints nothing (and never fails) if the wave isn't set up.
#
# Use it inside your own status line script:
#   seg="$(bash /path/to/statusline/wave-segment.sh)"

SPORE="$HOME/.config/ghostty/spore"
jq -rn --slurpfile s "$SPORE/spore.json" --slurpfile w "$SPORE/waves.json" '
  ($w[0]) as $W | ($s[0].wave // "") as $raw | ($W.aliases[$raw] // $raw) as $k
  | $W.states[$k] // empty
  | (.color | ltrimstr("#") | [.[0:2], .[2:4], .[4:6]] | map(
      (explode | map(if . >= 97 then . - 87 elif . >= 65 then . - 55 else . - 48 end)) as $d
      | ($d[0] * 16 + $d[1]) | tostring) | join(";")) as $rgb
  | "\u001b[38;2;\($rgb)m\(.emoji) \(.label)\u001b[0m"' 2>/dev/null
exit 0
