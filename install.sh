#!/bin/bash
# 🌲 Install: the forest, the light, the fireflies and the wave.
#
# Safe to run again: every step checks first, and anything it would replace
# is kept beside it as *.before-spore. Nothing is deleted.
# The repo stays the source: files are linked into place, so a `git pull`
# here updates the live setup. `./uninstall.sh` takes it all back out.
#
# What it touches:
#   ~/.config/ghostty/spore/        links to this repo + your own state
#   ~/.config/ghostty/config        one line: config-file = ?spore/spore.conf
#   ~/.claude/settings.json         CLAUDE_CODE_PLUGIN_DIRS (+ a status line
#                                   only if you don't have one)
#   ~/.zshrc                        a marked block: the `wave` command and the
#                                   Ghostty-only prompt

set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPORE="$HOME/.config/ghostty/spore"
GHOSTTY_CONFIG="$HOME/.config/ghostty/config"
CLAUDE_SETTINGS="$HOME/.claude/settings.json"
ZSHRC="$HOME/.zshrc"
MOD="$REPO/claude-mod/spore-wave"

say()  { printf '🌲 %s\n' "$*"; }
note() { printf '   %s\n' "$*"; }

command -v jq >/dev/null || { echo "jq is needed: brew install jq" >&2; exit 1; }

keep() { # keep a real file (not one of our links) before replacing it
  if [ -e "$1" ] && [ ! -L "$1" ]; then mv "$1" "$1.before-spore"; note "kept your $(basename "$1") as $(basename "$1").before-spore"; fi
}
link() { keep "$2"; ln -sfn "$1" "$2"; }

# 1. The files, linked into ~/.config/ghostty/spore
say "Linking the forest into $SPORE"
mkdir -p "$SPORE"
for f in spore.conf glow.template.glsl forest.jpg; do link "$REPO/ghostty/$f" "$SPORE/$f"; done
for f in wave waves.json seed seeds-panel; do link "$REPO/wave/$f" "$SPORE/$f"; done
link "$REPO/starship/starship.toml" "$SPORE/starship.toml"
chmod +x "$REPO/wave/wave" "$REPO/wave/seed" "$REPO/wave/seeds-panel" "$REPO/statusline/"*.sh

# 1b. Commands everywhere: tiny launchers in ~/.local/bin, so `wave` and
#     `seed` also work in shells that don't read ~/.zshrc (like the one an AI
#     assistant runs commands in).
BIN="$HOME/.local/bin"
mkdir -p "$BIN"
for cmd in wave seed seeds-panel; do
  printf '#!/bin/bash\nexec "$HOME/.config/ghostty/spore/%s" "$@"\n' "$cmd" > "$BIN/$cmd"
  chmod +x "$BIN/$cmd"
done
printf '#!/bin/bash\nexec "$HOME/.config/ghostty/spore/seed" --list "$@"\n' > "$BIN/seeds"
printf '#!/bin/bash\nexec "$HOME/.config/ghostty/spore/seed" --trees "$@"\n' > "$BIN/trees"
chmod +x "$BIN/seeds" "$BIN/trees"
# `tree 2` reads best, but many people have the classic `tree` folder tool.
# Only add ours if there's no other `tree`; `trees 2` always works.
if [ -f "$BIN/tree" ] && grep -q "config/ghostty/spore" "$BIN/tree"; then OUR_TREE=1
elif command -v tree >/dev/null 2>&1; then OUR_TREE=0; note "you already have a 'tree' command, so it's left alone: use 'trees 2' for tree 2"
else OUR_TREE=1; fi
if [ "$OUR_TREE" = 1 ]; then
  printf '#!/bin/bash\nexec "$HOME/.config/ghostty/spore/seed" --trees "$@"\n' > "$BIN/tree"; chmod +x "$BIN/tree"
fi
case ":$PATH:" in *":$BIN:"*) ;; *) note "add ~/.local/bin to your PATH to use wave and seed outside zsh";; esac

# 2. Ghostty: include the forest
say "Ghostty"
mkdir -p "$(dirname "$GHOSTTY_CONFIG")"
touch "$GHOSTTY_CONFIG"
# Two lines: the forest (linked from this repo) and the wave (your state).
# They're included separately because Ghostty resolves paths from where a
# file really lives, and the wave's files live with you, not in the repo.
if grep -q '^config-file = ?spore/wave.conf' "$GHOSTTY_CONFIG"; then
  note "already includes the forest and the wave"
else
  cp "$GHOSTTY_CONFIG" "$GHOSTTY_CONFIG.before-spore"
  grep -q '^config-file = ?spore/spore.conf' "$GHOSTTY_CONFIG" || \
    printf '\n# 🌲 Spore (forest + light). Remove these lines to turn it off.\nconfig-file = ?spore/spore.conf\n' >> "$GHOSTTY_CONFIG"
  printf 'config-file = ?spore/wave.conf\n' >> "$GHOSTTY_CONFIG"
  note "added the forest and the wave to $GHOSTTY_CONFIG"
fi

# 3. Your wave: personal state, never in the repo
if [ ! -f "$SPORE/spore.json" ]; then
  "$SPORE/wave" home >/dev/null
  say "Wave set to 🍵 home"
else
  "$SPORE/wave" "$(jq -r '.wave // "home"' "$SPORE/spore.json")" >/dev/null
  say "Wave kept as $(jq -r .wave "$SPORE/spore.json")"
fi

# 4. Claude Code: the mod (the wave reaches the AI) and the status line
say "Claude Code"
mkdir -p "$(dirname "$CLAUDE_SETTINGS")"
[ -f "$CLAUDE_SETTINGS" ] || echo '{}' > "$CLAUDE_SETTINGS"
cp "$CLAUDE_SETTINGS" "$CLAUDE_SETTINGS.before-spore"
tmp="$(mktemp)"
jq --arg mod "$MOD" '
  .env = (.env // {})
  | (.env.CLAUDE_CODE_PLUGIN_DIRS // "" | split(":") | map(select(. != "" and (endswith("/spore-wave") | not)))) as $others
  | .env.CLAUDE_CODE_PLUGIN_DIRS = ($others + [$mod] | join(":"))
' "$CLAUDE_SETTINGS" > "$tmp" && mv "$tmp" "$CLAUDE_SETTINGS"
note "the spore-wave mod loads in every new Claude Code session"
if [ "$(jq -r '.statusLine.command // ""' "$CLAUDE_SETTINGS")" = "bash $REPO/statusline/statusline.sh" ]; then
  note "the status line already shows the wave"
elif jq -e '.statusLine' "$CLAUDE_SETTINGS" >/dev/null; then
  note "you already have a status line, so it was left alone. To show the wave in it, add:"
  note "  \$(bash $REPO/statusline/wave-segment.sh)"
else
  tmp="$(mktemp)"
  jq --arg cmd "bash $REPO/statusline/statusline.sh" '.statusLine = {type: "command", command: $cmd}' "$CLAUDE_SETTINGS" > "$tmp" && mv "$tmp" "$CLAUDE_SETTINGS"
  note "added a status line with the wave"
fi

# 5. zsh: the wave and seed commands, and the golden-line prompt in Ghostty only.
#    The marked block is rewritten each time, so updates reach you.
say "zsh"
touch "$ZSHRC"
if grep -q '# >>> spore >>>' "$ZSHRC"; then
  sed -i.spore-tmp '/# >>> spore >>>/,/# <<< spore <<</d' "$ZSHRC" && rm -f "$ZSHRC.spore-tmp"
  note "refreshed the marked block"
else
  cp "$ZSHRC" "$ZSHRC.before-spore"
  note "added the wave and seed commands and the Ghostty prompt"
fi
cat >> "$ZSHRC" <<'EOF2'
# >>> spore >>>  (added by understory install.sh; ./uninstall.sh removes it)
# noglob: so a thought can end with "?" or hold a "*" (zsh would treat them
# as file patterns and refuse the line before seed ever saw it)
alias wave="$HOME/.config/ghostty/spore/wave"
alias seed="noglob $HOME/.config/ghostty/spore/seed"
alias seeds="noglob $HOME/.config/ghostty/spore/seed --list"
alias trees="noglob $HOME/.config/ghostty/spore/seed --trees"
[[ "$(whence -p tree 2>/dev/null)" == "$HOME/.local/bin/tree" ]] \
  && alias tree="noglob $HOME/.config/ghostty/spore/seed --trees"
alias seeds-panel="$HOME/.config/ghostty/spore/seeds-panel"
[[ "$TERM_PROGRAM" == "ghostty" ]] && command -v starship >/dev/null \
  && export STARSHIP_CONFIG="$HOME/.config/ghostty/spore/starship.toml"
# <<< spore <<<
EOF2
command -v starship >/dev/null || note "(the golden-line prompt needs Starship: brew install starship)"

say "Done. Open a new Ghostty window, and a new Claude Code session for the mod."
note "Turn the dial with: wave low | wave home | wave flow   (then ⌘⇧, in Ghostty)"
