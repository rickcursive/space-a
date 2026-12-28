# Design

## Context

See proposal.md - Why.

- `src/port.js` draws the cockpit top row in `hudLayout` (label widths are
  measured with `textWidth("FUEL")`, `textWidth("O2")`, `textWidth("SCR")` at
  `hudLayout`'s top-row block) and paints the labels in the frame draw
  (`drawText("FUEL", layout.fuelLabelX, ...)` etc.).
- The pickup log text is `logText(entry)` (`+3 FUEL`, `+2 O2`, `+1 SCR`) and
  its panel width is `textWidth("+8 FUEL") + pad * 2` in `logLayout`; the
  entry colours are `logColor` (fuel `#7fc48f`, oxygen `#a6ecff`, scrap
  `#c2ccda`), and the flying sprite is `logMask` (16x16 `fuelMask` /
  `oxygenMask` / `scrapMask`).
- `drawScrapMini(x, y, dim)` already clips an 11x11 window out of the 16x16
  `scrapMask` for the price pills and the station wallet.
- The cockpit top row is a 9 px band (`topY` to `actionY` in `hudLayout`), so
  the 16x16 sprites cannot be drawn at native size there.
- `cockpitHighlight` builds the tutorial cue rectangle from
  `o2LabelX..o2ValueX`, `fuelLabelX..fuelValueX`, `partsLabelX..partsValueX`.
- The help screen is a `ScreenView` with `lines : List String`, laid out by
  `screenLayout` (which measures `textWidth` per line) and drawn by
  `drawScreen` as plain `drawText` lines.
- The bitmap font has no `(` or `)`; wrapping is by character count
  (`wrapText`) and the dialogue reveal is by character index.

## Goals / Non-Goals

**Goals:**
- One icon-first vocabulary for resource quantities across cockpit, log and
  station, with words reserved for prose.
- The log entry's glyph matches the sprite that flew in.
- The how-to-play panel teaches the mapping with a single legend row.
- Reuse the existing mask/`drawMask`/clip machinery; keep `port.js` the only
  drawing file.

**Non-Goals:**
- A shared word/icon token model for prose (inline icons in sentences).
- Changing the station screen, price pills, catalogue, queue or ability
  slots, the world sprites, resource rules, costs or log lifetimes.
- Replacing the turn counter's word, or adding gauges for scrap.

## Decisions

### Icon-first quantities, words for prose
Resource quantities (cockpit top row, pickup log, station rows, pills) show
icon + number. Sentences (starting dialogue, cue dialogues, how-to-play) stay
words. Alternatives: words everywhere (wider HUD, half-symbols like `O2`/`SCR`
anyway, loses the sprite link); icons everywhere including prose (no words to
learn from, needs a token text pipeline).

### Mini icon set at ~9 px, oxygen redrawn
All three resource icons get 9x9 mini masks drawn by `drawResourceMini`,
shared by the cockpit top row, the pickup log and the how-to-play legend;
`drawScrapMini` (the 11x11 clip of the 16x16 `scrapMask`) stays for the price
pills and the station wallet. Oxygen is redrawn as a compact 9x9 mask rather
than cropped from the 16x16 because its thin diagonal bubbles turn to noise at
that size; fuel and scrap are solid shapes and redraw cleanly at 9x9.
Alternative: crop all three like `drawScrapMini` - rejected for oxygen after
checking the mask's stroke width, and rejected for the cockpit because a
cropped 11x11 clip would not fit the 9 px band.

### Log entry: icon first, then `+<amount>`
`<icon> +3` so the flying sprite lands on its own glyph, matching the icon +
number order used everywhere else. Alternative: `+3 <icon>` mirrors the old
`+3 FUEL` reading order but breaks the icon-first convention.

### Log panel width from icon + amount
`logLayout` width becomes icon width + gap + `textWidth("+8")` + padding, so
the panel narrows rather than staying sized for `+8 FUEL`.

### Cockpit top-row labels become icon slots
Each label slot in `hudLayout` measures `iconW + labelGap` instead of
`textWidth("FUEL") + labelGap`; the icons are drawn at the label origin and
the value/number offsets follow. `TURN` keeps its text width. `cockpitHighlight`
rects start at the icon origin instead of the label origin.

### Help legend as a row above the lines
The legend is not prose, so it is not a `lines` string. The help screen
carries a flag (or the layout gains a legend rect) and `port.js` draws three
icon + word pairs in one row above the help lines; the panel width accounts
for it. Alternatives: inline icons in the help strings (needs the token
pipeline), a new `ScreenView` field for a token list (more data for one row).

## Risks / Trade-offs

- [Oxygen mini icon reads as noise at 9 px] -> Redraw with a solid body and
  fewer strokes; verify in the dev server at both scales; colour still
  disambiguates (cyan vs green vs grey).
- [Narrow layout overlaps the top row] -> Icons are narrower than the old
  words (`SCR` 17 px vs 11 px icon), so the row shrinks; check the narrow
  tier visually.
- [Tutorial cue outline off by the icon width] -> Recompute the highlight
  rect from the icon origin; add/adjust a test that the cue rect covers the
  icon and value.
- [Log panel width stale] -> Derive from icon + amount so it never clips a
  two-digit amount.

## Open Questions

None blocking; the exact 9x9 oxygen pixel mask is a pixel-art iteration
during apply.
