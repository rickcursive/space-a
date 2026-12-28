# Design

## Context

See proposal.md - Why. Current state in `src/Main.elm` that shapes the approach:

- `drawView` computes `hoveredPath` (around line 7194) as `pathCoords target parents |> List.drop 1`, a plain BFS path from `queueOrigin` over `reachableCells` parents. `parents` is empty unless interactive.
- `tapTile` (5426) picks the commit rule: Laser armed -> `laserCommit model world (reachableCells model)`; otherwise `laserCommitOrPath model world`, which uses `laserCommit` when no ability is armed and the target is a known mineable tile, else `pathActions model world`.
- `laserCommit` (5521) returns `moveActions ++ [ Laser target ]`, choosing the shortest path to a firing tile in `laserReachOffsets (laserRange model)` that is in `parents` and fits `remaining` slots; `pathActions` (5137) returns the moves to a reachable tile from `reachableCells`.
- `blocked` (4953) treats a known mineable tile as passable only while the queue holds a `Laser` targeting it, so a queued mine makes an ordinary hover path enter that tile.
- The laser hover mark (7266) already gates on `isKnownMineable model target && laserCommit model target parents /= Nothing`; non-mineable tiles still get ordinary `hoverPath` while Laser is armed, even though clicking them is a no-op.
- `src/port.js` draws `frame.hoverPath` arrows as-is; no renderer change is needed.

## Goals / Non-Goals

**Goals:**
- One commit-derived hover preview: the dim arrows match the move actions a click would append for the hovered tile, including laser range and the remaining slots.
- Hovering a known mineable tile in range shows the approach path to its firing tile (no arrows even when the queue already holds a `Laser` on it, unless the queued-laser-click semantics commit differently).
- Nothing shown for tiles a click appends nothing for, such as a non-mineable tile while Laser is armed or an out-of-range mineable tile.

**Non-Goals:**
- No change to click/tap commit semantics, `laserCommit`, `pathActions`, reachable budget, outline, or the target marker.
- No preview of the trailing `Laser` action as an icon (the armed marker already indicates a mineable target).
- No change to `src/port.js` rendering or to tutorial scripting.

## Decisions

**Derive the preview from the commit rule, not BFS.** Introduce a small preview helper that mirrors `tapTile`'s decision and returns `Maybe (List Action)` (or the move coords): 
- `model.armed = Just (Laser _)`: only when `isKnownMineable model target` -> `laserCommit model target parents`; otherwise `Nothing` (no arrows).
- `model.armed = Nothing` and `isKnownMineable model target`: `laserCommit model target parents` (range- and slot-aware); `Nothing` -> no arrows.
- Otherwise: `pathActions model target` (which uses the reduced budget when armed with Scan/Ping and plain budget otherwise).
The `hoverPath` arrows are derived from that action list's leading cardinal moves, converted to coords / `ArrowView` from `queueOrigin`. Because the action list is rooted at `queueOrigin` (existing `pathActions`/`laserCommit` do the fold from `queueOrigin`), the arrow chain is identical to today's `arrowsFrom (queueOrigin model)`. Alternative considered: keep BFS for ordinary tiles and special-case only mineable tiles - rejected, it leaves the Laser-armed non-mineable mismatch and duplicates the decision logic.

**Firing-tile approach arrows, not the mineable tile.** `laserCommit` already returns the moves to the firing tile plus the trailing `Laser target`; dropping the third `Laser` action yields the approach coords. No arrow enters the mineable tile, matching the existing "clicking commits path to a firing tile" rule.

**Queued-Laser-routed mineable tile.** When the queue holds a `Laser target`, `blocked` lets BFS pass through the tile; `laserCommit` for a hovered known mineable tile with no ability armed still chooses the shortest firing path (and with `d = {0,0}` the tile itself is a candidate), so the preview stays the action list `laserCommit` returns, consistent with the click. If no firing path fits, `Nothing` -> no arrows.

**Armed hover mark unchanged in gating.** The mark logic at 7261-7276 already gates Laser on `laserCommit /= Nothing`; the change only removes the mismatch that `hoverPath` still showed arrows for a non-mineable hovered tile while Laser is armed, by deriving `hoveredPath` from the helper above. The mark for Scan/Ping stays as is.

**No renderer change.** `frame.hoverPath` keeps its `List ArrowView` shape and origin (`queueOrigin`), so `port.js` continues to draw dim arrows and skip marked tiles.

## Risks / Trade-offs

- [Hovering a queued-laser-routed mineable tile previously showed a walk onto the tile; after the change it shows the firing-tile approach] -> intended; this matches what a click commits (the next `Laser target` plus the shortest firing path).
- [Hovering a non-mineable tile with Laser armed now shows no arrows] -> intended: clicking it is a no-op, so the preview stops advertising a path.
- [Tests that assert `frame.hoverPath` for mineable or Laser-armed tiles] -> update/add tests listed in tasks; existing tests using ordinary tiles and Scan/Ping armed are unaffected.
- [A hovered out-of-range mineable tile still shows the target marker] -> unchanged and intended by the Path preview requirement.

## Migration Plan

Single Conventional Commit on the feature branch with code, tests, synced main specs and the archived change. No data migration; revert the commit to roll back.
