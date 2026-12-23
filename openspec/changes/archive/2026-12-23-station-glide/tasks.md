# Tasks

## 1. Station anchor as run state

- [x] 1.1 In `src/Main.elm`, add `stationAnchor : Coord` and `cleared : Set (Int, Int)` to `Model`; derive `stationCells`/`onStation` from the model anchor and thread the live anchor through `tileAtWithIndex`, `tileCodeAt`, `arrivedAtStation`, `evaluate`, `submit`, `finishPhase` and `init` (`stationAnchor = stationCoord`, `cleared = Set.empty`), keeping the constant `stationCoord` as the world-generation anchor for `corridor`, `inCorridorBox`, `scheduledAt` and tutorial ranking. Verify with tests that a moved anchor resolves its new 2x2 footprint to `Station`, old footprint tiles fall back to terrain or `Empty` via `cleared`, and the initial corridor/tutorial tests still pass.
- [x] 1.2 Add `stationAnchor` and `cleared` to `SavedRun`, `snapshot`, `encodeSave`, `decodeSave` and `restoreRun`; bump `saveVersion` to 2; verify round-trip tests save/restore a moved station anchor and cleared footprint, and an old-version save is ignored without `CONTINUE`.

## 2. Station destination and pathfinding

- [x] 2.1 Add `stationBlocked : Seed -> Set (Int, Int) -> Coord -> Bool` (known obstacle, `clusterSize seed c >= 3`, 4-connected capped flood over full seeded terrain) and a bounded cardinal BFS from the anchor with budget 32 (unseen passable, parent links for the path); verify tests that a known cluster of 1-2 debris tiles does not block, a cluster of 3+ blocks and routes around, and unseen tiles are passable.
- [x] 2.2 Add `stationDestination : Model -> Maybe Coord` choosing a tile on the depth-32 frontier via `hash seed turn salt` (deterministic sort), falling back to the deepest reachable layer when the frontier is empty; verify tests for determinism across seeds/turns, frontier membership, and empty-frontier fallback.

## 3. Glide on first undock

- [x] 3.1 Add a glide execution phase driven by `stepFrame` that moves `stationAnchor` one tile along the BFS path per move duration while input is frozen, no `tick`/fuel/oxygen change and no `known` writes; on completion set `stationAnchor = destination`, `screen = ScreenPlaying`, `interactive = True`. Verify tests for frame-by-frame anchor advance, frozen input mid-glide, no resource/tick/known change, and the final anchor/screen.
- [x] 3.2 Wire `UNDOCK` in `updateScreen`: when the station has not moved, union the old footprint into `cleared`, compute the path and start the glide; when it has already moved, keep today's `leaveStation` behaviour. Verify tests that the first undock clears the old footprint and starts the glide, a second undock leaves the anchor unchanged, and the ship stays on its docked tile.

## 4. Integration and checks

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build`; confirm the full suite and build pass, and check the station glide visually in the browser (first undock glide, old footprint empty, station hidden in fog until explored, second undock static).

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied; keep code, synced main specs and the archived change in one Conventional Commit.
