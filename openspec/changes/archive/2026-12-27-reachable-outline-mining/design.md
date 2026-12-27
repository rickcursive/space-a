# Design

## Context

See `proposal.md` - Why.

Relevant current code in `src/Main.elm`:

- `reachableCells` builds a bounded BFS (`Parents`) from the queue end, skipping
  known blocked tiles; `blocked` is "known && blocksMovement".
- `reachableBorders` maps the BFS keys to viewport tiles through
  `bordersForCells`, which emits a side unless the neighbour is another
  highlighted tile **or** `blocked model` (the `skipNeighbour` argument).
- `tapTile` routes Laser-armed taps through `laserCommit`, which finds an
  adjacent reachable tile via `pathActions` and appends `Laser target`; a plain
  tap falls through to `pathActions model world`.
- `drawView` builds `frame.borders` from `reachableBorders` and the port paints
  them as 1px `fillRect` segments.

## Goals / Non-Goals

**Goals:**
- Closed, grid-aligned contour around the reachable region, its adjacent known
  obstacles and the connected obstacle clusters behind them.
- Known mineable tiles that are mineable with the remaining slots stay in the
  contour.
- A plain tap on a known mineable tile queues path + `Laser` with the same fit
  rules as arming Laser.

**Non-Goals:**
- No rounded or anti-aliased outline rendering; `src/port.js` stays unchanged.
- No change to pathfinding, selection rules for empty tiles, or the Laser
  action's cost/yield rules.
- No change to armed-Laser behaviour or the tutorial script (the tutorial taps
  still arm Laser first).

## Decisions

### Outline region = reachable ∪ blocked tiles adjacent to it (one layer) plus their connected cluster
Build a `Set (Int, Int)` of outline cells: start from the reachable BFS keys,
then flood-fill over `blocked model` tiles from every blocked neighbour of the
reachable set. Emit an edge for each side of an outline cell whose neighbour is
not in the outline set. The `skipNeighbour` parameter of `bordersForCells` goes
away.

_Alternative_: only union the directly touching blocked tiles. Rejected: a
thicker cluster would get an internal seam and the far face would be missing.
_Alternative_: run the BFS itself through mineable tiles so they are reachable.
Rejected: BFS reachability drives selection (`pathActions` would let the ship
walk into a mineable tile); mineable tiles must stay blocking for movement.

### Mineable tiles in the outline are added only when clickable
A known mineable tile joins the outline cell set only if `laserCommit` can
produce a fitting action list for it right now (adjacent reachable tile, path +
one `Laser` within remaining slots). This reuses the existing `laserCommit` so
the highlight and the click agree.

### Direct click on a mineable tile reuses `laserCommit`
In `tapTile`, before the plain `pathActions model world` branch, if the tapped
tile is a known mineable tile, run `laserCommit model world (reachableCells
model)` and append its actions if `Just`. If `Nothing`, fall back to the existing
behaviour (no path because the tile is blocked). No ability arming required, and
the queue actions are ordinary moves + `Laser`, so Undo and submit work
unchanged.

## Risks / Trade-offs

- Large connected obstacle cluster → the outline extends past the movement
  range along the cluster's outer face. Accepted by design choice.
- `laserCommit` is called twice (outline computation and tap); both are pure
  and cheap over a small BFS.
- Existing test `outline skips edges next to known debris` encodes the old rule;
  it must be rewritten to assert the new closed outline.
