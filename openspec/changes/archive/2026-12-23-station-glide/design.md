# Design

## Context

See `proposal.md` - Why. Current state that shapes the approach (after the
2x2 station change on `main`):

- `stationCoord = startCoord + (16, 0)` is a constant anchor; `stationCells`
  and `onStation` derive the 2x2 footprint from it. `tileAtWithIndex` returns
  `Station` for `onStation c` before the ring/corridor/seeded rolls.
- `corridor`, `inCorridorBox`, `scheduledAt` and tutorial route ranking are
  anchored on the constant `stationCoord` and `startCoord`.
- `blocked model c` is fog-limited (`known`), checks `blocksMovement` on the
  tile, and ignores collected cells. `reachableCells` is a bounded cardinal
  BFS from `queueOrigin` using `blocked`.
- `ScreenStation` actions run in `updateScreen`; `UNDOCK` calls
  `leaveStation { model | screen = ScreenPlaying }`. Execution phases live in
  `Exec` (`remaining`, `current`, `phase`, `followUp`, `elapsed`) driven by
  `stepFrame`/`startNextPhase`/`finishPhase`, with per-phase durations.
- `SavedRun` / `encodeSave` / `decodeSave` persist the run; `saveVersion = 1`.
  `persistValue` saves on `"undock"` when leaving `ScreenStation`.
- `Tile = Station` resolves only by coordinate; `tileCodeAt` writes the
  quadrant digit for station tiles; `known` hides unseen tiles from rendering.

## Goals / Non-Goals

**Goals:**
- A deterministic, replayable station glide (seed + turn) that reuses the
  player's navigation rules with a cluster-size exception.
- Station anchor as run state without disturbing world generation (corridor,
  salvage, tutorial) anchored on the initial `(16, 0)`.
- Glide animation on the frame clock with input frozen and no world tick.
- Save/restore of the moved station.

**Non-Goals:**
- Changing the player's own `blocked`/`reachableCells` rules; the cluster
  exception is station-only.
- Re-authoring the station sprite or renderer; `port.js` consumes the same
  quadrant tile codes.
- Making the new station site reachable or corridor-connected; the station may
  land behind unseen debris.
- Multiple glides per run or a station path that reacts to the player.

## Decisions

### Station anchor becomes model state

Add `stationAnchor : Coord` and `cleared : Set (Int, Int)` to `Model`.
`stationCells` / `onStation` / `tileAtWithIndex` / `tileCodeAt` and every
docking check (`arrivedAtStation`, `evaluate`, `submit`, `finishPhase`) read
the live anchor. The constant `stationCoord` stays as the world-generation
anchor for `corridor`, `inCorridorBox`, `scheduledAt` and tutorial ranking.

`tileAtWithIndex` resolves in this order: live station footprint -> `Station`;
`cleared` -> `Empty`; start/ring/corridor/seeded as today. Old footprint tiles
are already in `known`, so the player sees them as empty after departure.

Alternative: keep `stationCoord` constant and offset the station elsewhere.
Rejected: every station consumer would need two coordinates and the docking
checks would diverge.

### First undock triggers the glide

`stationAnchor == stationCoord` marks "not yet moved". On `UNDOCK` from
`ScreenStation` when not moved: clear the old footprint (`cleared` union old
footprint), compute the glide path, set `stationAnchor` to the destination,
and record `glide = Just { path, elapsed = 0 }` as a purely visual animation.
The save happens on `UNDOCK` itself (like refuel/upgrade); the glide is not a
save blocker and does not change any game rules. When already moved, `UNDOCK`
just returns to play.

Alternative: make the glide an execution phase that freezes `interactive` and
persists at the end. Rejected: the glide is purely visual, so it should not
gate persistence or snapshotting.

### Destination from seed + turn on the depth-32 BFS frontier

Station BFS is a bounded cardinal BFS from the anchor with budget 32 over a
station-specific blocked predicate. `hash seed turn salt` picks an index into
the depth-32 frontier (sorted deterministically); when the frontier is empty,
use the deepest reachable layer. The BFS parent links give the glide path.

### Station blocked predicate: known obstacles, clusters >= 3

`stationBlocked seed known c` = `known c` and `blocksMovement (tileAtWithIndex
...)` and `clusterSize seed c >= 3`. Cluster size is a capped 4-connected
flood over the full seeded terrain (`seededTile`/corridor resolution, ignoring
fog), stopping once it reaches 3. Unseen tiles are passable and nothing is
revealed.

Alternative: 8-connected clusters or flood the whole cluster. Rejected:
movement and BFS are cardinal, and the cap keeps the predicate O(1)-ish per
candidate.

### Glide animation and rendering

The glide is a visual-only state (`Glide { path, elapsed }`) advanced on the
frame clock. `stationAnchor` already holds the destination; `stationVisualAnchor`
interpolates the tile along `path` for drawing (`tileCodeAt` uses the visual
anchor, while docking, `blocked` and save data use `stationAnchor`). The
station footprint masks terrain it passes over (no pickup, no damage, no
`known` writes). Interactive input checks `executing`, which still includes
`glide`, so taps, hovers and HUD actions are ignored while it plays. No `tick`,
fuel or oxygen change.

Alternative: snap the anchor on `UNDOCK`. Rejected: the user chose an animated
glide.

### Save version bump

`SavedRun` gains `stationAnchor` and `cleared`; `saveVersion` goes from 1 to 2.
`restoreRun` sets `stationAnchor = saved.stationAnchor` (defaulting to
`stationCoord` for unturned saves), restores `cleared`, and unions only the
initial footprint `stationCells` into `saved.known` for legacy-save
normalisation, so a moved station's destination footprint stays unseen until
explored. `persistValue` saves on `"undock"` when leaving `ScreenStation`, the
same as the other station actions.

Alternative: derive the anchor from seed + turn at restore. Rejected: a save
taken mid-run would have to replay every undock, and the path depends on
`known` at undock time.

## Risks / Trade-offs

- [Station can glide behind unseen debris and become unreachable] -> Accepted
  gameplay consequence; the player explores to re-find it. No corridor
  guarantee for the new site.
- [Fog-limited BFS plus cluster flood costs on each undock] -> Cap the cluster
  flood at 3 cells; BFS budget is 32.
- [Existing tests assume `stationCoord` constant] -> Update fixtures to the
  live anchor; keep world-gen tests on the constant.
- [Save version bump invalidates old saves] -> Existing incompatible-version
  handling ignores old saves and shows the title without `CONTINUE`.
- [Glide crosses the ship or salvage] -> Footprint masks terrain while
  passing; docking only triggers on the ship's own move onto a station tile.

## Migration Plan

1. Add `stationAnchor`/`cleared` to `Model` and `SavedRun`, thread the live
   anchor through `onStation`/`tileAtWithIndex`/docking checks, bump
   `saveVersion`, handle restore defaults.
2. Implement the station BFS (fog-limited, cluster >= 3), depth-32 destination
   hash, and glide execution phase.
3. Wire first `UNDOCK` to the glide; later undocks return to play.
4. Update/add tests and run `devenv test` and the build.

Rollback: revert the single change commit; old saves are ignored by version
mismatch as today.
