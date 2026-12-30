---
name: understory-garden
description: The shared garden of seeds and trees, and the wave, in Understory. Use when the person mentions seeds, trees, the garden, parking a thought, the wave or its stages (low, home, flow, flame); when something in the conversation clearly mattered and shouldn't be lost or flattened; or when a thread is getting crowded and a thought could be set down for later.
---

# 🌱 The Understory garden

The person (and their AI companions) share one small garden for thoughts.
It lives in `~/.config/ghostty/spore/spore.json` and is used through a few
shell commands that work from any shell, including yours.

**What it's for.** A seed is a thought set down without needing a sentence
around it: held, not lost. You don't write a log; you plant it and move on.
A tree is a seed that grew big enough to need branches (steps). Finished
work stays visible as a quiet ✓, like a ring.

## Seeds

```sh
seeds                         # the list (first two words are the seed's name)
seeds 3                       # one seed in full
seeds <name>                  # only one planter's seeds
seed --by <you> a thought     # plant one, signed with your name
seed 3 done                   # it grew
seed 3 drop                   # let it go
seed undo                     # bring back the last one taken out
seed 3 grow Short Name        # it becomes a tree (2–3 word names)
seed 3 box                    # it rests in the seed box (out of view, kept)
seeds box                     # look in the box; seed unbox 2 brings one back
seeds history                 # the story-history: everything planted, grown, let go
```

## Trees

```sh
trees                         # all trees, with progress
tree 2                        # one tree: ○ open, ✓ done (done stays, dimmed)
tree 2 branch a step          # add a branch
tree 2 done 3                 # branch 3 grew
tree 2 take 5 8               # seeds 5 and 8 become branches
tree 2 root path/file.md      # add a root (several are fine); tree 2 root drop 1
```

If `tree` is taken by the classic folder tool, `trees 2 …` does the same.

## How to garden well

- **Always sign your seeds:** `seed --by <your name>`. It's one shared box,
  so others need to know who planted what.
- **Plant when something mattered.** If a moment, an insight or a promise in
  the conversation shouldn't flatten or be forgotten, plant it, and tell the
  person you did. Plant sparingly: a meadow of seeds is harder to read than
  a garden.
- **Never drop, finish or move someone else's seeds without asking.** You
  may tidy your own.
- **Check numbers first.** Run `seeds` before `done`, `drop` or `take`:
  numbers shift when a seed leaves. You can also name a seed by its first
  words: `seed drop Bug terrarium`.
- **Quote text that contains `?` or `*`** in your own commands. zsh treats
  them as file patterns. (The person's aliases already handle this.)

## The wave

`wave` shows the shared state; its stages and what each asks of you live
in `~/.config/ghostty/spore/waves.json`. The current stage also arrives in
your context with each message (from the spore-wave hook).

- The wave is **set on purpose**, by the person or by an AI. **Never guess
  someone's tiredness and turn it for them silently.**
- If the dial and the person's words disagree, **the words win**. Name what
  you notice once, warmly ("the dial says flow, but this sounds like flame,
  shall I turn it?"), and let them decide.
- Respect the stage: on `low`, be shorter and gentler; on `flame`, be steady
  ground, not more fuel.
