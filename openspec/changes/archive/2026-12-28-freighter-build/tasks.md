# Tasks

## 1. Freighter part world state

- [x] 1.1 Add `PartKind` (`Cockpit | Hull | Engine | Cargo`), its id/name/price table and `partAt : Model -> Coord -> Maybe PartKind` backed by a new `placed : Dict ( Int, Int ) PartKind` on `Model`; verify with `devenv test` that a fresh run has an empty `placed` map and that `partAt` reads it back
- [x] 1.2 Add a `FreighterPart PartKind` tile constructor and resolve it in `baseTileAt` after station/cleared and before start/ring/seed/corridor; verify unit tests for: placed part overrides seeded debris, cleared set beats placed part, station footprint beats placed part
- [x] 1.3 Make `blocksMovement` true for `FreighterPart` and leave `isMineableTile` false; verify tests for a blocked move into a part and for `tileAt` of the part tile
- [x] 1.4 Encode the new tile in `cellCode` as code `8` plus a kind digit and draw it in `tileCode`; verify a test that `cellCode`/`tileString` reflects a placed part and that the terrain pathfinding routes around it
- [x] 1.5 Make `stationBlocked` reject known placed freighter parts so the glide path and destination never land on a part; verify with a test that places a part on the glide destination candidate and asserts the chosen destination and path avoid it
- [x] 1.6 Extend `SavedRun` with `placed`, bump `saveVersion` to 5, encode/decode it through `encodeSave`/`fullSaveDecoder`/`snapshot`/`restoreRun`/`seedOnly` and filter unknown part names; verify a save round-trip test preserves parts and an old-version save is ignored

## 2. Placement rules

- [x] 2.1 Add `canBuild` and the `buildMode`/`armedPart`/`placedThisTurn` fields on `Model`, reset on a new run and restore, and implement the `BuildToggle`/`SelectPart`/`PlacePart`/`ExitBuild` messages; verify with tests that entering/leaving clears `armed`/`hovered`/`armedPart` and changes nothing else
- [x] 2.2 Implement `placePart` with all rejections (unseen, station, ship tile, occupied part, over budget, unaffordable, non-adjacent after the first part), overwrite of seeded content, scrap deduction and `placedThisTurn` increment; verify tests for each rejection, the first-part-anywhere rule, adjacency accept/reject, overwrite, and remaining budget
- [x] 2.3 Route `Submit` in build mode through the existing turn resolution, reset `placedThisTurn` and keep build mode; verify tests that oxygen drops, turn advances, the placed count resets and build mode stays active
- [x] 2.4 Add the placement save trigger to `persistValue` and verify a test that a placement produces a save payload containing the part; confirm existing turn-end save still fires after build-mode Submit
- [x] 2.5 Wire `TileTap` in build mode to `placePart` instead of path queueing and verify tapping a tile in build mode never appends to the queue and a blocked tap changes nothing

## 3. Builder HUD in the cockpit

- [x] 3.1 Extend the `HudView` sent to the renderer with the build block (catalogue parts with price/enabled/armed, placed count, action limit) and route new HUD labels (`build`, `exit`, `part:<kind>`) through `hudMessage`; verify a test that the build fields appear only in build mode
- [x] 3.2 Implement the builder HUD layout and drawing in `src/port.js` (catalogue row replacing ability slots, part sprites and price pills, placed counter, `EXIT`, Submit) and the `BUILD` control in the cockpit HUD; verify with `devenv shell --no-tui -- build` and an inspection of both wide and narrow layouts
- [x] 3.3 Add pointer hit-testing for the builder controls and the cockpit `BUILD` control; verify a test that HUD clicks in build mode send builder actions and do not tap world tiles
- [x] 3.4 Add the `B` key toggle and route keys `1`-`4` in build mode to part selection, keeping `Space` as Submit and `M` as map; verify tests for the `B` toggle gating (queue empty, not executing, dialogue done, tutorial off) and the digit selection
- [x] 3.5 Update the how-to-play/help text with the build mode controls and verify the help screen still draws without clipping in `devenv shell --no-tui -- build`

## 4. Part rendering and maps

- [x] 4.1 Define the four 16x16 part sprites and palettes in `src/port.js` and draw code `8` in `renderTileLayer`; verify the build succeeds and the four kinds are distinct masks
- [x] 4.2 Draw code `8` in `drawMinimapTile` and the full map path; verify tests that the minimap/full-map tile string includes the part code and that the world, minimap and map codes agree
- [x] 4.3 Verify the tile layer cache refreshes on placement (cache key includes `world.tiles`) and the world redraws after a placement; confirm by inspecting the cache-key path

## 5. Integration

- [x] 5.1 Run the full suite with `devenv test` and the build with `devenv shell --no-tui -- build`; verify both pass with the new tests
- [x] 5.2 Re-read the delta specs against the implementation and verify every requirement and scenario has a matching test or a manual check noted in the task summary

## Workflow follow-up

- Archive the change after review with `openspec archive freighter-build` (code, synced main specs and the archived change in one Conventional Commit).
