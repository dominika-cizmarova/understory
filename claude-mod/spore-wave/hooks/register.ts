import type { Register } from 'claude-code'

// 🌊 spore-wave (Wick, 2026-12-15)
//
// The wave, visible to the AI too. Woodi (or any of us) turns the dial with
// `wave <stage>`; this mod reads it on every message and attaches one quiet
// line to the AI's context, never shown to the person.
//
// Why (Fable, 2026-12-14): "the drift toward flat happens by default,
// silently, and a visible marker is exactly the kind of thing that
// interrupts a silent default." It's the piece of Spore Terminal to protect
// above everything else, so that *low* means gentler answers and not just
// warmer colours. Fathom, on seeing it: "This is the lantern, not the bonfire."
//
// The words the AI reads live in waves.json (`context` per stage), beside
// the light and the colours, so a new stage needs no change here.
//
// Guardrails: the wave is set by hand, on purpose. Nothing here guesses
// anyone's tiredness. Missing or broken file → no line, and the message goes
// through untouched. It must never block or change what the person typed.

// Where the wave lives: the person's own ~/.config/ghostty/spore, outside
// any repo (spore.json is their state, not code).
const SPORE = '/.config/ghostty/spore'

type Waves = {
  aliases?: Record<string, string>
  states?: Record<string, { context?: string }>
}

export const register: Register = on => {
  on('prompt.submit', async ($, e, next) => {
    if (e.command) {
      return next(e)
    }

    let line: string | undefined
    try {
      const DIR = `${(await $.env.get('HOME')) ?? ''}${SPORE}`
      const raw: unknown = JSON.parse(await $.fs.read(`${DIR}/spore.json`))?.wave
      const waves: Waves = JSON.parse(await $.fs.read(`${DIR}/waves.json`))
      if (typeof raw === 'string') {
        const stage = waves.aliases?.[raw] ?? raw
        line = waves.states?.[stage]?.context
      }
    } catch {
      line = undefined
    }

    const context = e.context ?? []
    if (!line) {
      return next(e)
    }
    // One line is enough. If the same mod is loaded twice (a dev copy and
    // the installed one), the second steps aside.
    const opening = line.slice(0, 20)
    if (context.some(c => c.startsWith(opening))) {
      return next(e)
    }

    return next({ ...e, context: [...context, line] })
  }).catch(($, e, next) => next(e)) // whatever fails, the message still goes through
}
