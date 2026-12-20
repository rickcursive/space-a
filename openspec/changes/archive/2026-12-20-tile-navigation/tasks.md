# Tasks

## 1. Navigation logic in `src/Main.elm`

- [x] 1.1 Add `interactive : Bool` and `hovered : Maybe Coord` to `Model` and initialise them off in `init`; verify build with `devenv shell --no-tui -- build`.

- [x] 1.2 Implement queue origin, committed queue path (deduplicated over `Scan`), and bounded cardinal BFS (depth = `maxActions - length queue`) producing the reachable set and shortest path that treats unseen tiles as passable and avoids `known` non-collected `Debris`; verify with unit tests in `tests/GameTest.elm` covering detour around known debris, unseen passable, radius shrinking with queue length, and full queue reaching only the origin.

- [x] 1.3 Add `TilePos` port types and incoming ports `tileHover : (Maybe TilePos -> msg) -> Sub msg`, `tileTap : (TilePos -> msg) -> Sub msg`; add `HoverTile (Maybe TilePos)` and `TapTile TilePos` messages wired in `update`, converting viewport `(col, row)` to world coord via `gridSize` and `model.ship`, and implement the ship-tap toggle plus two-tap/one-click commit; verify with tests that the first tap previews, the second tap appends, and tapping the ship toggles the mode.

- [x] 1.4 Implement appending selected path as `North`/`East`/`South`/`West` queue actions within `maxActions`, and clear `interactive`/`hovered` on `Submit` and on non-`Playing` status; verify with tests that appending respects the action limit, appended moves resolve on submit, and `Undo` removes one appended step.

- [x] 1.5 Extend `DrawView` with `interactive`, `reachable`, `queuePath`, `hoverPath`, and `target`, computed with the existing `tileViewAt` mapping; verify `devenv shell --no-tui -- build` succeeds and `drawView` places overlays only when `interactive` is true.

## 2. Canvas input and rendering in `src/port.js` and `index.html`

- [x] 2.1 Add `pointermove` (mouse only), `pointerleave`, and `click` listeners on the canvas translating `clientX/Y` to `(col, row)` through `getBoundingClientRect()`, `scale`, and `tileSize`, sending `tileHover`/`tileTap`; verify manually in the dev server (`devenv shell --no-tui -- dev`) that hover updates the preview and clicks commit.

- [x] 2.2 Render overlays from the extended `DrawView` (reachable tint, dim queue path, bright hover path, target ring for in- and out-of-range hover) without changing tile drawing; verify visually that radius, path preview, and target marker appear on hover.

- [x] 2.3 Verify the full interaction flow with `devenv test` and the dev server: tap ship toggles mode, mouse hover preview, click commits, touch emulation requires two taps, and `Submit` exits the mode.

## Workflow follow-up

- Archive the change after implementation and verification are complete.
