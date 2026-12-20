# Tasks

## 1. Rocky debris tiles

- [x] 1.1 Add `variant : Int` to `TileView` (`src/Main.elm:114-119`), computed in `tileViewAt` from the tile's world coordinate, and verify with a test that two tiles at the same world coordinate keep the same variant when the camera shifts
- [x] 1.2 Draw debris as a jagged rock cluster in `src/port.js`: 2-3 pixel-mask variants with a dark base, notched silhouette, highlight/shadow tones and a 1px outline, indexed by `variant`; verify in the dev server at 2x and 3x scale that debris reads as a rock and neighbours differ

## 2. Path arrows

- [x] 2.1 Replace `queuePath`/`hoverPath : List TilePos` in `DrawView` (`src/Main.elm:80-81`) with arrow-step views carrying `{ col, row, dir }`, deriving each step's direction in `drawView` from consecutive positions (ship -> queue steps; queue end/ship -> hover steps), and verify with tests covering the direction of committed steps and the queue/hover seam
- [x] 2.2 Render path overlays in `src/port.js` as a faint tile tint plus a bright arrow per committed step and a dimmer arrow per hover step, using overlay colours not used by any tile kind; verify in the dev server that committed and hover paths read as arrows and are not confused with adjacent debris
- [x] 2.3 Update the path preview tests in `tests/GameTest.elm:568-617` for the arrow-step view shape (length and membership assertions) and verify `devenv test` passes
- [x] 2.4 Verify `devenv shell --no-tui -- build` succeeds and check in the dev server that arrows stay aligned with tiles while the camera pans

## 3. Interactive auto-submit

- [x] 3.1 In `src/Main.elm`, auto-submit (`beginExecution`) from the interactive path-commit branch of `tapTile` and from `MenuScan` when the queue reaches `maxActions`; verify with tests that a path filling the queue submits and closes interactive mode and the menu, that `Scan` filling the queue submits, that HUD `AddAction` to a full queue does not submit, and that `MenuScan` on a full queue does not submit

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
