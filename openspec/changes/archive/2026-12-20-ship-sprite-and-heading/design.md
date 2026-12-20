# Design

## Context

See proposal.md - Why.

Current rendering in `src/port.js:758-764` draws the ship as two `fillRect` calls (an 8x8
`#f4f8ff` block and a 2x2 `#7fd8ff` dot) at `Math.floor(view.shipX) + 4`. `view.shipX/Y`
are fractional logical pixels computed in `drawView` (`src/Main.elm:1507-1514`) from
`shipTileFloat` (`src/Main.elm:860-891`), which tweens during `MovePhase` and nudges during
`BumpPhase`.

The model (`src/Main.elm:231-249`) has `ship : Coord` but no heading. `movesBetween`
(`src/Main.elm:1049`) already maps two coordinates to a cardinal `Action`, and
`stepWithEvents` emits `Moved from to` / `Bumped target` events that `startNextPhase`
turns into phases.

The tile loop and `drawRock`/`drawOxygen`/`drawFuel` use a shared `drawMask(mask, colors,
x, y)` (`src/port.js:166-177`) with 16x16 string masks and a tone map.

## Goals / Non-Goals

**Goals:**
- One nose-up rocket mask as the single source of art; the other three headings are
  rotated in `port.js`.
- Heading and thrusting derived from existing execution phases; no new timers or clocks.
- Transparent sprite background so the ship sits over any tile (empty, station) without
  a dark base square.

**Non-Goals:**
- No change to game rules, reachability, collision, salvage, fog, HUD layout or queue.
- No turn animation (the heading snaps when the phase starts, it does not tween rotation).
- No multi-frame animation besides the flame flicker.

## Decisions

- **Heading state.** Add `type Dir = DN | DE | DS | DW` (or reuse the four move
  constructors) and `heading : Dir` to `Model`, initial `DE`. Update it in
  `stepWithEvents` when `Moved from to` (direction from `movesBetween from to`) or
  `Bumped target` (direction from `model.ship` toward `target`); leave it unchanged on
  `Scanned`, `Salvaged` and `Ticked`. Alternative: compute heading in `drawView` from
  `exec.current`; rejected because the heading must persist after a turn ends.
- **Thrusting flag.** `thrusting` is true while `exec.phase` is `MovePhase` or
  `BumpPhase`, false otherwise; computed in `drawView`. No new model field.
- **DrawView fields.** Add `shipHeading : String` (one of `"N"`, `"E"`, `"S"`, `"W"`) and
  `thrusting : Bool`. `port.js` picks the rotated mask by heading.
- **Rotation in `port.js`.** Keep the 16x16 mask drawn nose-up and rotate the mask grid
  for E/S/W (a pure index transform in `drawMask`, or precomputed rotated arrays built
  once at load). Precomputed arrays are simpler to read and avoid per-frame allocation.
- **Flame.** Separate 16x16 flame mask drawn below the hull after the ship, only when
  `view.thrusting`; 2-frame flicker chosen from `Date.now() / 80` (or frame counter) so
  it animates while frames run. Flame reuses the existing fuel palette (`#ffd27a`
  highlight, `#f08a24` mid) to keep the colour space small.
- **Palette reuse.** The ship stays within the palette already in `port.js`: hull
  neutrals, canopy `#7fd8ff` (the overlay cyan), red stripe `#e05555` (the one new hue,
  appearing nowhere else), outline `#0e141f` (the debris base). No new colour families.
- **Ship draw call.** `drawMask(shipMask[heading], shipColors, sx, sy)` with the same
  `Math.floor` positioning as now, centred in the 16px tile; no base fill so the tile
  underneath shows through. Outline colour dark (`#0e141f`-like) keeps contrast on pale
  station tiles and dark space.

## Risks / Trade-offs

- [Sprite clashes with path arrows or target outline] -> Hull uses light neutral and a
  red stripe; red appears nowhere else, and the dark outline separates the canopy
  (`#7fd8ff`, shared with the overlay family) from path arrows and the target outline.
- [Rotation bug flips or transposes the art] -> Rotation is verified by a small probe
  script (row/column counts, corner checks) before visual review.
- [Flame flicker frozen when no frames run] -> Flicker only matters while thrusting, and
  `view.animating` is true during phases, so animation frames are running.
