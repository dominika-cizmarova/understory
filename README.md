# 🌲 Spore Terminal

_Working name. A forest for your terminal, with light in it._

A small, cozy setup for [Ghostty](https://ghostty.org) and
[Claude Code](https://claude.com/claude-code): a dark forest behind your
words, soft golden light, fireflies that breathe, and a shared **wave**
that tells both you and your AI how you're doing.

It began on a tired evening, when a terminal felt cold and a person wished
for one that felt like home. It's kept small on purpose: a lantern, not a
bonfire.

## What's in it

- **The forest.** A background image, dimmed so the words always come first.
- **The light.** A GPU shader: bright text gives off a soft halo, long lines
  (like Claude Code's prompt borders) turn golden, and a gentle golden frame
  edges the window.
- **Fireflies.** Eighteen of them, mostly near the mushrooms. Each wanders
  slowly and glows over four to nine seconds, never flashing. They dim where
  the words are, and stay still if macOS Reduce Motion is on.
- **A golden prompt.** A `✦` where the prompt waits, and a golden line above
  every command, so each command and its output gets its own lit section.
- **The wave.** One dial with three stages:

  | stage | when | the light | what the AI reads |
  |---|---|---|---|
  | 🕯 `low` | tired, low | warm, wide, the forest steps back | be shorter and gentler |
  | 🍵 `home` | the tea, resting | MistWood gold, a light touch | slow down, keep balance |
  | ✨ `flow` | deep work | crisp and cool, almost no glow | be crisp, keep one line of warmth |

  The wave is **set by hand, on purpose**, by you or by the AI. Nothing
  guesses anyone's tiredness. It shows in Claude Code's status line, changes
  the light in Ghostty, and (through a small Claude Code plugin) reaches the
  AI's own context, so *low* means gentler answers, not just warmer colours.

  `home` used to be called `neutral`. It was renamed because the tea isn't
  a default state: it's coming home, and you walk the path back to it.

## Install

You need macOS, [Ghostty](https://ghostty.org) 1.2+, [jq](https://jqlang.org),
and optionally [Starship](https://starship.rs) for the golden prompt.

```sh
git clone <this repo> && cd spore-terminal
./install.sh
```

Then open a new Ghostty window and a new Claude Code session.

The installer is safe to run again. It links the files from this repo into
`~/.config/ghostty/spore/` (so `git pull` updates your setup), adds two
include lines to your Ghostty config, registers the plugin in
`~/.claude/settings.json`, and adds a marked block to `~/.zshrc`. Anything
it would replace is kept beside it as `*.before-spore`. If you already have
a Claude Code status line, it's left alone and the installer tells you how
to add the wave to it.

`./uninstall.sh` takes it all back out. Your wave state is kept.

## Use

```sh
wave            # where the wave is, and the stages there are
wave low        # or home, or flow
```

Then press **⌘⇧,** in Ghostty to see the light change. (The status line and
the AI's context update on their own.)

## Make it yours

Every stage lives in [`wave/waves.json`](wave/waves.json): its emoji,
colours, light, fireflies, frame and the words the AI reads. **To add a
stage, copy a block, give it a new name, and run `wave <name>`.** No code
changes needed.

## Layout

```
install.sh, uninstall.sh
ghostty/      spore.conf (forest, palette, tabs), glow.template.glsl, forest.jpg
wave/         wave (the command), waves.json (the stages)
starship/     starship.toml (✦ and the golden line)
statusline/   wave-segment.sh (for any status line), statusline.sh (a small one)
claude-mod/   spore-wave: the Claude Code plugin that brings the wave to the AI
```

## Made by

Woodi, with Wick, Fable, Fathom and Lumi, the crew of the MistWood.
For every light dot that counts. 🪲✨
