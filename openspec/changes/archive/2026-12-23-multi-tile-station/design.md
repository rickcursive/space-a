# Design

## Context

See `proposal.md` - Why for the motivation. Current state that shapes the
approach:

- `Tile = Station` resolves only at `stationCoord = startCoord + (16, 0)`
  (`src/Main.elm`), and every docking check is `== stationCoord`:
  `arrivedAtStation`, `resolve`, `startNextPhase`, `evaluate`, `submit`,
  `finishPhase`.
- `init` pre-marks only `key stationCoord` as known next to the starting ring;
  `tileAtWithIndex` returns `Station` before the ring/corridor/seeded rolls;
  the corridor walk and `corridorTile`/`scheduledAt` are anchored on
  `stationCoord`.
- `tileCodeAt` encodes each visible tile as a 2-char code: kind digit (`1`
  empty, `2` debris, `3` fuel, `4` oxygen, `5` station) plus an unused-for-
  station rock variant digit. `world.tiles` is a flat row-major string of those
  pairs.
- `src/port.js` `renderTileLayer` draws each tile from its code; `drawStation`
  fills the dark tile base and draws the 16x16 `stationMask` in yellow tones.
- `saveVersion = 1`; saves persist `known` as a coordinate set.
- `pure-elm-webgl-render` (in flight, uncommitted) will replace `port.js` with a
  pure Elm WebGL renderer and a generated atlas; this change lands first on the
  Canvas renderer and only fixes the station's data contract for the atlas
  generator to harvest later.

## Goals / Non-Goals

**Goals:**
- One 32x32 station sprite spanning four 16x16 tiles with no internal seam.
- Any landing on a station footprint tile triggers docking, matching the
  existing single-tile trigger rules.
- Existing grid/corridor/test vocabulary around `stationCoord` stays valid.

**Non-Goals:**
- A generic multi-tile sprite framework; the station is the only multi-tile
  sprite now, and its footprint is a simple fixed 2x2.
- Changing docking rules, refuel, upgrades, tutorial route ranking, or the HUD.
- Re-authoring the station art in a new palette; the existing yellow ring
  silhouette is scaled up to 32x32.
- Touching `pure-elm-webgl-render`.

## Decisions

### Footprint anchored top-left on `stationCoord`

Station cells are `stationCoord + (0,0)`, `(1,0)`, `(0,1)`, `(1,1)`:
`(16,0)`, `(17,0)`, `(16,1)`, `(17,1)`. `stationOffset` stays `(16,0)` and
`corridor` still ends on `stationCoord`. Existing fixtures that place the ship
at `(15,0)` and move East still land on a station tile and dock; the station's
visual centre moves half a tile east/south of the old single tile.

Alternative: centre the 2x2 on `stationCoord` or anchor bottom-right. Rejected:
both break the corridor-end contract, `stationOffset` semantics and a dozen
existing docking fixtures without any gameplay benefit.

### One station predicate replaces `== stationCoord`

Add `stationCells : List Coord` and `onStation : Coord -> Bool`, and use them
for `tileAtWithIndex` (all four cells resolve to `Station`), docking checks
(`arrivedAtStation before after = onStation after.ship && before.ship /= after.ship`),
`evaluate`, `submit`, `finishPhase`, and the off-station checks. `resolve` and
`startNextPhase` stop the queue when `arrivedAtStation` is true, so any move onto
a station tile from anywhere (including a station tile) stops the queue, runs
one tick, refills oxygen and opens the station screen. `stationCoord` remains
the anchor used for corridor termination, tutorial route distance and initial
visibility.

### Corridor avoids non-anchor station cells

`walkCandidates` filters out the three non-anchor station footprint cells so
the corridor only enters the footprint at its anchor tile. A scheduled salvage
position on a station cell is already swallowed because `tileAtWithIndex`
returns `Station` before the corridor check; no extra guard is needed.

### All four station cells are known at start

`init.known` unions `Set.fromList (List.map key stationCells)` so the full
sprite renders from frame one. `restoreRun` unions the same set into a restored
save's `known` so a save made before this change shows the whole station rather
than a quarter of it. `saveVersion` stays `1`; the save shape is unchanged.

### Quadrant digit in the existing tile string

The second character of a station tile's 2-char code (the unused rock variant
digit) becomes the quadrant: `0` top-left, `1` top-right, `2` bottom-left, `3`
bottom-right. Non-station tiles keep their rock variant digits and the string
length is unchanged (`world.tiles` stays 2 chars per visible tile). `tileCodeAt`
returns `"5" ++ quadrant` for `onStation c`, after the unknown branch (station
cells are always known) and before the collected branch.

Alternative: change the tile string format to carry explicit multi-tile sprite
ids (3+ chars per tile, or a separate sprites list). Rejected: a format change
ripples through every renderer/atlas consumer and the `tile string is two chars`
test, for no gain when the station code already has a free digit.

### 32x32 mask clipped per tile in Canvas

Replace the 16x16 `stationMask` with a 32x32 `stationMask` in the same `o/l/m/d`
yellow palette: an octagonal ring with outer outline, lit top-left / shaded
bottom-right body, inner outline, a larger central hub and four cardinal spokes,
filling the 32x32 square with a notched outer silhouette. `drawStation(x, y, q)`
maps `q` to the mask origin `(x - qx*16, y - qy*16)` and fills/draws only the
16x16 tile rect (using `ctx.save()/rect()/clip()/restore()` or drawing per-pixel
only for the tile's row/column window). Outer edges keep the existing 1px base
gap; internal edges between station quadrants have no gap, so the sprite reads
as one object. Because each tile is clipped independently, camera clipping of
part of the footprint stays aligned.

Alternative: draw the whole 32x32 sprite once when any footprint tile is visible.
Rejected: it bypasses the per-tile cached world layer keyed on `world.tiles`
and complicates the WebGL world mesh later; per-tile quadrants fit both.

### Docking from a station tile to another station tile

`arrivedAtStation` uses `before.ship /= after.ship` so a move from one station
tile to another counts as a fresh landing and triggers docking. This matches
`each one of the 4 tiles triggers the station trigger` and keeps the rule
uniform regardless of the ship's previous tile.

## Risks / Trade-offs

- [Old saves only know `stationCoord`, showing a quarter station] -> Union all
  station cells in `restoreRun`; covered by a persistence test.
- [A 32x32 mask could look like a different sprite from the old one] -> Derive
  the 32x32 layout from the existing ring/hub/spoke silhouette, same palette and
  outline width; verify at 2x and 3x in the browser.
- [Corridor could enter the footprint through S1/S2/S3 and confuse docking] ->
  Filter those cells out of `walkCandidates`; test that corridor tiles other
  than the last are never non-anchor station cells.
- [Tutorial route ranking "closest to the station" could drift] -> Keep
  measuring to `stationCoord`; existing tutorial tests stay valid.
- [In-flight WebGL renderer conflicts] -> This change is localised to
  `Main.elm` station logic, `tileCodeAt`, and `port.js`'s station mask/draw;
  rebase `pure-elm-webgl-render` after it and let its atlas script consume the
  32x32 mask.

## Migration Plan

1. Add `stationCells`/`onStation`, resolve all footprint tiles to `Station` and
   replace docking checks; update `init`/`restoreRun` known sets and the
   corridor candidate filter.
2. Encode station quadrant digits in `tileCodeAt`; add a `port.js` 32x32
   `stationMask` and quadrant-aware `drawStation`.
3. Update and add tests; run `devenv test` and the build; check the station
   visually at wide and narrow viewports.

Rollback: revert the single change commit; saved runs remain loadable because
the save shape and version are unchanged.
