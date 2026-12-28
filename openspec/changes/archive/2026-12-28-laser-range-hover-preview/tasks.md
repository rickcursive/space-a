# Tasks

## 1. Commit-derived hover preview

- [x] 1.1 In `src/Main.elm`, add a preview helper near `drawView` that mirrors the click commit decision for the hovered tile: `armed = Just (Laser _)` -> `laserCommit` only for a known mineable tile, otherwise `Nothing`; `armed = Nothing` and known mineable -> `laserCommit`; otherwise `pathActions`.
- [x] 1.2 Replace the BFS `hoveredPath` computation in `drawView` (around line 7194) with coordinates derived from that helper's move actions (drop the trailing `Laser`), keeping `arrowsFrom (queueOrigin model)` and the `interactiveNow` gating unchanged.
- [x] 1.3 Confirm the laser hover mark still gates only on committable mineable targets and that Scan/Ping hover previews are unchanged.

## 2. Tests

- [x] 2.1 Add a test in `tests/GameTest.elm` that hovering an in-range known mineable tile (no ability armed, and with Laser armed) previews the firing-tile approach arrows and never an arrow on the mineable tile itself, matching the actions a click appends.
- [x] 2.2 Add a test that hovering an out-of-range known mineable tile (no ability, or Laser armed) shows the target marker but no hover path arrows.
- [x] 2.3 Add a test that hovering a non-mineable tile while Laser is armed shows no hover path arrows and no laser marker.
- [x] 2.4 Add a test that hovering a known mineable tile while the queue holds a `Laser` targeting it previews the same moves a click would append (laserCommit firing path), not a walk onto the tile.
- [x] 2.5 Run `devenv test` and check no existing hover preview tests regressed.

## 3. Verification

- [x] 3.1 Run `openspec validate laser-range-hover-preview` and fix any spec warnings introduced by this change.
- [x] 3.2 Build with `devenv shell --no-tui -- build`.
