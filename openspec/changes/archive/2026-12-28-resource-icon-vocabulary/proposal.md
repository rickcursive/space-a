# Proposal

## Why

The UI refers to the three resources (fuel, oxygen, scrap) in two different
ways: the cockpit top row and the pickup log spell them out (`FUEL`, `O2`,
`SCR`, `+3 FUEL`), while the station screen, the price pills, the part
catalogue, the queue slots and the ability slots use their pixel-art icons.
A yield even changes representation mid-flight: the mined sprite flies to the
log and lands as text. Aligning on one convention makes the cockpit read at a
glance, keeps the world sprite → HUD glyph link, and stops the same resource
from looking like two different things.

## What Changes

- **Icon vocabulary for quantities**: every place that shows a resource
  amount shows its icon plus a number instead of a word.
  - Cockpit top row: `FUEL` / `O2` / `SCR` labels become mini icons, with the
    number beside each (`[fuel] [gauge] 12`, `[o2] [gauge] 8`,
    `[scrap] 14`). The turn counter keeps the word `TURN` (not a resource).
  - Pickup log: `+3 FUEL` becomes `[icon] +3` (icon first, matching the
    flying sprite landing on its glyph).
  - Tutorial cockpit cue highlights follow the new icon positions.
- **Words stay for prose**: the starting dialogue, tutorial cue dialogues and
  the how-to-play panel keep spelling out fuel, oxygen and scrap.
- **Legend row in `HOW TO PLAY`**: one row of icon + word pairs
  (`[fuel] FUEL`, `[o2] OXYGEN`, `[scrap] SCRAP`) at the top of the help
  panel, teaching the mapping without inline icons in sentences.
- **Mini icon set**: fuel and oxygen get ~9 px mini masks for the 9 px
  cockpit band (scrap already has `drawScrapMini`); oxygen is redrawn at that
  size rather than cropped.
- No change to the station screen, price pills, part catalogue, queue slots or
  ability slots (already icon-first), and no change to resource rules, costs
  or the pickup log lifetime.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `canvas-hud`: the cockpit HUD resource labels are icons with numbers; the
  pickup log entries are icon + amount instead of `+<amount> FUEL` / `O2` /
  `SCR`; the tutorial highlight rectangles track the icon positions; the
  how-to-play panel carries the icon + word legend row.
- `game-flow`: the how-to-play panel requirement gains the icon + word legend
  row for fuel, oxygen and scrap.
- `mining`: the ice capacity scenario that names the pickup log entry
  `+2 FUEL` follows the icon + amount form.
- `station-hub`: the scrap-from-mining requirement that says the cockpit
  labels the counter `SCR` becomes the scrap icon plus its number.

## Impact

- `src/port.js`: mini icon masks/draw helpers for fuel and oxygen, cockpit
  top-row layout (`hudLayout`) and drawing, `logText`/`logLayout`/
  `drawPickupLog` become icon + amount, `cockpitHighlight` rects, help
  screen legend row.
- `src/Main.elm`: help screen lines/layout for the legend row if the legend
  is layout data; no resource rule changes.
- `tests/GameTest.elm`: any test asserting the cockpit label strings or the
  help screen line list.
- Main specs synced on archive: `canvas-hud`, `game-flow`, `mining`,
  `station-hub`.
