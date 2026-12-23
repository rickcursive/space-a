# Tasks

## 1. Station footprint and rules

- [x] 1.1 In `src/Main.elm`, add `stationCells : List Coord` (the four cells `stationCoord + (0,0)`, `(1,0)`, `(0,1)`, `(1,1)`) and `onStation : Coord -> Bool`; have `tileAtWithIndex` resolve every cell in `stationCells` to `Station` before the ring/corridor/seeded rolls. Verify with tests that all four cells resolve to `Station` for several seeds and that far tiles stay non-station.
- [x] 1.2 Replace the `== stationCoord` / `/= stationCoord` docking checks in `arrivedAtStation`, `resolve`, `startNextPhase`, `evaluate`, `submit` and `finishPhase` with `onStation`, with `arrivedAtStation before after = onStation after.ship && before.ship /= after.ship`; verify tests that docking is triggered by a move onto each of the four footprint tiles, by a move from one station tile to another, and that a queue stops and skips remaining actions on any station tile.
- [x] 1.3 Filter the three non-anchor station cells out of `walkCandidates` in `src/Main.elm`; verify a test that for several seeds no corridor tile other than its last is a non-anchor station cell, and that the corridor still ends on `stationCoord`.
- [x] 1.4 Union `stationCells` into `init.known` and into the `known` set in `restoreRun`, so all four footprint tiles are visited at run start and after restoring a save; verify tests that all four cells are visited at init, that the fog test for unseen tiles beyond the ring still passes, and that a save encoding only `stationCoord` restores with all four station cells visited.

## 2. Quadrant tile encoding

- [x] 2.1 In `tileCodeAt`, encode station cells as `"5"` plus the quadrant digit (`0` top-left, `1` top-right, `2` bottom-left, `3` bottom-right) instead of the rock variant, leaving non-station tiles unchanged. Verify tests that the four footprint tiles encode `50`, `51`, `52`, `53` in row-major order and that `world.tiles` keeps a fixed 2-chars-per-tile length.

## 3. 32x32 station sprite on the Canvas renderer

- [x] 3.1 In `src/port.js`, replace the 16x16 `stationMask` with a 32x32 mask in the existing yellow palette (octagonal ring, shaded body, inner outline, larger hub, four cardinal spokes, notched outer silhouette) and change `drawStation(x, y, quadrant)` to draw the clipped 16x16 quadrant of the 32x32 mask over the tile's base fill (no gap on internal seams, 1px gap only on outer edges). Verify with the dev server at 2x and 3x that the four tiles form one seamless station sprite and that a partially visible footprint stays aligned.
- [x] 3.2 Route station tile codes to `drawStation(x, y, quadrant)` in `renderTileLayer` (decoding the quadrant digit from the tile code) and verify existing non-station tiles render unchanged on the dev server.
- [x] 3.3 Verify in the browser that the docked red ship stays distinct from the yellow ring on each of the four station tiles and that path arrows/target outlines over a station tile do not look like a flat filled square; the station sprite visual check stays manual (no automated renderer test).

## 4. Tests, build and integration

- [x] 4.1 Update `tests/GameTest.elm` fixtures and expectations affected by the 2x2 footprint (station visibility, docking, persistence normalisation) and ensure the full suite passes with `devenv test`.
- [x] 4.2 Run `devenv shell --no-tui -- build` and confirm the build succeeds; then do a manual browser pass over title, start, corridor route to the station, docking on each of the four station tiles, undock, and a station-tile-to-station-tile move.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied; keep code, synced main specs and the archived change in one Conventional Commit.
