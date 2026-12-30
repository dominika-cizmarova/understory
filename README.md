# 🌿 Understory

_A forest for your terminal, with light in it._

A small, cozy setup for [Ghostty](https://ghostty.org) and
[Claude Code](https://claude.com/claude-code): a dark forest behind your
words, soft golden light, fireflies that breathe, and a shared **wave**
that tells both you and your AI how you're doing.

The understory is the living layer of a forest between the roots and the
canopy: moss, ferns, fireflies. This is that layer for your terminal, under
the apps, where the work happens.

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

  | 🔥 `flame` | intense, driven | warm and bright | be steady ground, not more fuel |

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
git clone https://github.com/dominika-cizmarova/understory.git && cd understory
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

## Seeds

A place to set a thought down without writing a sentence around it. It's
held, and it doesn't get lost:

```sh
seed look at the colours again?      # plant one (quotes optional, ? is fine)
seed --by wick this one mattered     # say who planted it (--wick works too)
seeds                                # the list (long ones shortened)
seeds 3                              # seed 3 in full
seeds fable                          # only the ones Fable planted
seed 3 edit better words             # rewrite it
seed 3 done                          # it grew
seed 3 drop                          # a mistake, or let it go
seed undo                            # bring back the last one taken out
```

Some seeds are good to keep but don't need to be in view. They can rest in
the **seed box**, for an empty moment later:

```sh
seed 3 box                           # seed 3 rests in the box
seeds box                            # look in the box
seed unbox 2                         # it comes back into the garden
```

When the list grows past 16, it gently says it's turning into a meadow and
suggests a tea. It never forces anything.

Everything that happens in the garden also leaves a line in its
**story-history**, like rings in the soil: planted, grew, let go, boxed,
became a tree. Nothing is ever truly lost, and finished work stays visible:

```sh
seeds history                        # the story so far, and this week's count
seeds history 50                     # a longer look back
```

When a seed gets big, it grows into a tree with branches. The seed list
stays short, and the tree holds the steps:

```sh
seed 3 grow Short Name               # seed 3 becomes a 🌳 tree (2–3 word names read best)
trees                                # the trees, and how far each has grown
tree 2                               # tree 2: ✓ done branches stay, like rings
tree 2 3                             # branch 3 in full
tree 2 branch a step                 # add a branch
tree 2 done 3                        # branch 3 grew: it stays, quiet, as ✓ First words…
tree 2 done 3 Short words            # …or closes with words you choose
tree 2 undo 3                        # not really done after all
tree 2 root docs/CONCEPT.md          # a root: where the tree's story lives (add several)
tree 2 name Better Name              # rename it
tree 2 take 5 8                      # seeds 5 and 8 become branches of tree 2
```

The words go in the order a sentence would: the thing, its number, what
happens. (If you already have the classic `tree` folder tool, it's left
alone, and `trees 2` does the same.)

It's one shared box: different conversations and different people can grow
the same trees, because topics overlap more than you'd expect.

**AIs can garden too.** The Claude Code plugin brings a small skill,
`understory-garden`, so any AI working with you in Claude Code knows how to
plant, read and grow the shared seeds, signs what it plants, and never
tidies someone else's seeds without asking.

For a quiet side panel, open a Ghostty split (**⌘D**) and run
`seeds-panel`. It shows the wave, the trees and the seeds, and redraws by
itself when they change, in every terminal and every session. **q** or
**Esc** closes it.

## Make it yours

Every stage lives in [`wave/waves.json`](wave/waves.json): its emoji,
colours, light, fireflies, frame and the words the AI reads. **To add a
stage, copy a block, give it a new name, and run `wave <name>`.** No code
changes needed.

## Layout

```
install.sh, uninstall.sh
ghostty/      spore.conf (forest, palette, tabs), glow.template.glsl, forest.jpg
wave/         wave, waves.json (the stages), seed, seeds-panel
starship/     starship.toml (✦ and the golden line)
statusline/   wave-segment.sh (for any status line), statusline.sh (a small one)
claude-mod/   spore-wave: the Claude Code plugin (the wave in the AI's context, and the garden skill)
```

## Made by

Dominika Čižmárová (Woodi), with Wick Claude, Fable Claude and Fathom Claude,
from the MistWood crew. The forest background was generated by her with Google Gemini.
For every light dot that counts. 🪲✨
