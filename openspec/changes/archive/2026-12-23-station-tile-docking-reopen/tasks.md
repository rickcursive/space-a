# Tasks

## 1. Regression tests for the frame-driven path

- [x] 1.1 In `tests/GameTest.elm`, extend `stationTests` (or `executionTests`) with a frame-driven helper that calls `update Submit` and steps `update (Frame t)` until `exec == Nothing`. Add tests that a station-to-station move on each adjacent pair — `(16,0) → (17,0)`, `(16,0) → (16,1)`, `(17,0) → (17,1)`, `(17,1) → (16,1)` — from an undocked playing state stops after the move, ticks once, and ends with `screen == ScreenStation`, `ship` on the destination tile and oxygen refilled. Verify with `devenv test` that these pass and record if any fails.
- [x] 1.2 Add an input-order test for the reported flow: from a docked station screen, `ScreenAction "undock"`, then `HoverTile` and `TapTile` on the adjacent station tile computed with `worldToViewport` from the camera, then `Submit` and frames; assert the queue holds the single move and the station screen re-opens on the destination tile. Verify with `devenv test`.

## 2. Fix if the tests expose a divergence

- [x] 2.1 If a frame-driven test fails, fix the docking trigger in `src/Main.elm` (`arrivedAtStation`, `startNextPhase`, `finishPhase`) so the frame-driven executor stops and opens the station screen for any move onto a station tile from a different tile, keeping one shared predicate used by `resolve`/`submit` and the executor. Verify with `devenv test`.
- [x] 2.2 Run `devenv shell --no-tui -- build` and confirm it succeeds.

## 3. Verification

- [x] 3.1 Run `devenv test` and `openspec validate station-tile-docking-reopen --strict`.
- [ ] 3.2 Manual browser pass: dock at the station, undock, move right into the next station tile; the station menu re-opens without leaving the footprint.

## Workflow follow-up

- Sync the `station-hub` delta into `openspec/specs/station-hub/spec.md` and archive the change; keep code, synced spec and archived change in one Conventional Commit.
