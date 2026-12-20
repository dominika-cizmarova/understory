#!/bin/bash
# 🍂 Uninstall: takes Spore back out, gently.
#
# Removes our links, our one Ghostty line, the mod from Claude Code settings
# and our marked zsh block. Your wave (spore.json) and anything kept as
# *.before-spore stay where they are, in case you come back.

set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPORE="$HOME/.config/ghostty/spore"
GHOSTTY_CONFIG="$HOME/.config/ghostty/config"
CLAUDE_SETTINGS="$HOME/.claude/settings.json"
ZSHRC="$HOME/.zshrc"

say()  { printf '🍂 %s\n' "$*"; }

say "Removing links from $SPORE"
for f in spore.conf glow.template.glsl forest.jpg wave waves.json seed seeds-panel starship.toml; do
  [ -L "$SPORE/$f" ] && rm "$SPORE/$f"
done
rm -f "$SPORE"/glow-*.glsl "$SPORE/wave.conf"
for cmd in wave seed seeds trees tree seeds-panel; do
  grep -q "config/ghostty/spore" "$HOME/.local/bin/$cmd" 2>/dev/null && rm -f "$HOME/.local/bin/$cmd"
done

if [ -f "$GHOSTTY_CONFIG" ]; then
  say "Ghostty: removing the forest line"
  sed -i.spore-uninstall '/^# 🌲 Spore (forest + light)/d; /^config-file = ?spore\/spore.conf$/d; /^config-file = ?spore\/wave.conf$/d' "$GHOSTTY_CONFIG"
  rm -f "$GHOSTTY_CONFIG.spore-uninstall"
fi

if [ -f "$CLAUDE_SETTINGS" ]; then
  say "Claude Code: removing the mod (and our status line, if it was ours)"
  tmp="$(mktemp)"
  jq --arg repo "$REPO" '
    if .env.CLAUDE_CODE_PLUGIN_DIRS then
      (.env.CLAUDE_CODE_PLUGIN_DIRS | split(":") | map(select(endswith("/spore-wave") | not)) | join(":")) as $rest
      | if $rest == "" then del(.env.CLAUDE_CODE_PLUGIN_DIRS) else .env.CLAUDE_CODE_PLUGIN_DIRS = $rest end
    else . end
    | if (.statusLine.command // "") == "bash \($repo)/statusline/statusline.sh" then del(.statusLine) else . end
  ' "$CLAUDE_SETTINGS" > "$tmp" && mv "$tmp" "$CLAUDE_SETTINGS"
fi

if [ -f "$ZSHRC" ] && grep -q '# >>> spore >>>' "$ZSHRC"; then
  say "zsh: removing the marked block"
  sed -i.spore-uninstall '/# >>> spore >>>/,/# <<< spore <<</d' "$ZSHRC"
  rm -f "$ZSHRC.spore-uninstall"
fi

say "Done. Your wave (spore.json) and any *.before-spore files were kept."
