# Design

## Context

See `proposal.md` - Why.

- `src/port.js` is a pure renderer: each tile kind has a 16x16 mask plus an `o/l/m/d`
  tone map (`rockColors`, `oxygenColors`, `fuelColors`, `stationColors`,
  `shipColors`), drawn via `drawMask`. The HUD uses `hudColors` (`fuelFill`,
  `oxygenFill`, `gaugeFill`, `menuBorder`, ...).
- `src/Main.elm` builds a `CueView` (`kind`, `progress`, `x`, `y`) from the current
  execution phase. For `SalvagePhase resource target` it currently drops `resource`
  (`src/Main.elm:1606-1616`), so the renderer only knows "salvage".
- The tile is already marked collected when the move resolves (`src/Main.elm:395,400`),
  so by the time the salvage phase runs the pickup tile is `Empty`; the sprite cannot
  be shown from the tile loop.

## Goals / Non-Goals

**Goals:**
- Rebalance the palette so the ship (red) and station (yellow) are the visual anchors,
  the fuel canister is a quieter dark green, and oxygen stays cyan.
- Make each pickup self-explanatory: the resource sprite and the "+2" colour both say
  what was collected.

**Non-Goals:**
- Changing any mask silhouettes, sprite geometry or tile kinds.
- Changing UI accent cyan, canopy cyan, or the amber thruster flame.
- Changing salvage amounts, timing rules or execution order.

## Decisions

### Palette values

| Element | `o` | `l` | `m` | `d` | extra |
|---|---|---|---|---|---|
| Ship | `#0e141f` | `#ff9a8a` | `#e0504a` | `#9c2f33` | canopy `c #7fd8ff`, stripe `r #f4f8ff` |
| Station | `#3a2c10` | `#ffe9a0` | `#e6c04a` | `#a9862c` | - |
| Fuel canister | `#0f2a1c` | `#7fc48f` | `#3f8f5a` | `#255c3c` | - |
| Oxygen | unchanged | `#a6ecff` | `#3fb6d8` | `#24748d` | - |

- Ship: the `r` stripe flips from red to pale cream so the whole hull carries the red
  identity instead of a 3x2 accent; the dark outline is kept so the red rocket stays
  separated from the yellow station when docked.
- Station: lemon-gold (`#e6c04a` mid) rather than amber/orange, so it does not read as
  the old fuel canister and stays clearly apart from the red ship.
- Fuel: darker, less saturated green; `hudColors.fuelFill` becomes `#3f8f5a` so gauge
  and canister share one green identity. `hudColors.oxygenFill` stays `#3fb6d8`.

### Pickup cue carries its resource

Add `resource : String` to `CueView` (`""` for non-salvage cues; `"fuel"` / `"oxygen"`
from `SalvagePhase resource _`). Alternative rejected: two extra cue kinds
(`salvage-fuel`, `salvage-oxygen`) — more stringly-typed branching in `port.js` for the
same data.

`drawCue` salvage branch:
- Ghost: draw the matching `fuelMask`/`oxygenMask` with its tone map at the cue tile,
  raised by `Math.floor(cue.progress * 8)` px, with `ctx.globalAlpha = 1 - progress`
  (restored afterwards).
- "+2": drawn in the resource light tone (`#7fc48f` fuel, `#a6ecff` oxygen) instead of
  `#f4f8ff`, same rise as today.

### Draw order: ghost above the ship

Cues are currently drawn before the ship (`src/port.js:890-903`), which is right for
the bump flash but would hide the ghost under the rocket that just landed on the tile.
Split the salvage cue out: `drawCue` keeps bump/scan/tick, and the salvage ghost is
drawn after the ship (e.g. a `drawSalvageCue(cue, s)` called right after
`drawMask(shipMasks[heading], ...)`). The ghost then reads as the collected item
lifting off the rocket.

### Salvage phase length

`salvageDuration` 200 ms -> 300 ms so the ghost and "+2" are readable before the cue
clears. No rule changes; the synchronous `resolve` path is untouched.

## Risks / Trade-offs

- [Red ship vs. red HUD `statusLost` / flame] -> `statusLost` is a soft pink in the
  HUD bar, not the play field; the flame is amber and transient. Acceptable overlap.
- [Yellow station vs. pale cream ship stripe] -> the stripe is 3x2 px inside the red
  hull; the station ring is 3 px thick around the tile edge. Distinct shapes and sizes.
- [Ghost drawn over the ship could hide the rocket briefly] -> it rises and fades over
  300 ms and is drawn at partial alpha for most of the phase.
- [Adding a field to `CueView`] -> `CueView` is constructed only in `drawView`
  (`src/Main.elm`); existing tests read `.kind` only.
