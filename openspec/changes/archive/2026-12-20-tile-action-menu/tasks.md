# Tasks

## 1. Menu state and tap handling

- [x] 1.1 Add `menu : Maybe Coord` to `Model` (initial `Nothing`), clear it in `submit` and when interactive mode toggles off, and verify existing tests still pass with `devenv test`
- [x] 1.2 Add the queue-end menu branch to `tapTile`: when interactive, queue non-empty, `menu == Nothing`, `world == hovered`, and `world == queueOrigin model`, open the menu without changing the queue; verify with a test that tapping the endpoint reopens a closed menu and leaves `queue` unchanged
- [x] 1.3 Toggle the menu closed when tapping the queue-end tile again while it is open; verify with a test that the second endpoint tap clears `menu` and leaves `queue` unchanged
- [x] 1.4 Close the menu and process the tap normally when tapping any other tile while the menu is open; verify with a test that tapping another reachable tile clears `menu` and previews/commits that tile
- [x] 1.5 Confirm an empty queue does not open the menu (ship-tile toggle branch runs first) and that a non-empty all-`Scan` queue whose origin equals the ship tile still toggles mode; verify with tests
- [x] 1.6 Open the menu as soon as a reachable tile is committed (queue changed and new origin differs from the ship), not only on the endpoint tap; verify with tests for commit, unreachable commit, and endpoint-tap close

## 2. Menu actions

- [x] 2.1 Add menu messages (`MenuScan`, `MenuUndo`) and handle them in `update`: `MenuScan` appends `Scan` via `addAction` and clears `menu`; verify with a test that the queue gains one `Scan` and `menu` becomes `Nothing`
- [x] 2.2 Disable `Scan` when the queue holds `maxActions`; verify with a test that at the limit the queue is unchanged and the menu closes
- [x] 2.3 Wire the `Submit` option to the existing `submit` path and clear `menu`; verify with a test that the turn resolves, `menu` clears, and `interactive` turns off
- [x] 2.4 Add a `MenuUndo` option: remove the last queued action, keep the menu open at the new queue end, close it when the queue empties or the new end is the ship tile; verify with tests

## 3. Menu overlay

- [x] 3.1 Render the menu in `view` as an absolutely positioned `div` inside `#app` with `Scan`/`Undo`/`Submit` buttons when `menu` is `Just coord`, positioned from the canvas rect reported by `port.js` (`canvasRect` port), `worldToViewport`, `tileSize`, `pixelScale`; verify in the dev server (`devenv shell --no-tui -- dev`) that the menu appears flush against the queue-end tile
- [x] 3.2 Flip the menu to the left of the tile near the canvas right edge and clamp it vertically inside the canvas; verify by opening the menu at the rightmost reachable column and on a narrow viewport
- [x] 3.3 Confirm moving the mouse from the canvas onto a menu button does not close the menu (canvas `pointerleave` clears `hovered` but `menu` persists) and that clicking a button fires only the menu message, not a canvas tap; verify manually in the dev server on mouse and touch emulation

## 4. Integration checks

- [x] 4.1 Run `devenv test` and verify all navigation and new menu tests pass
- [x] 4.2 Run `devenv shell --no-tui -- build` and verify the build succeeds with no warnings
- [x] 4.3 Play a turn in the dev server: preview, commit, open the menu, Scan, open again, Submit, and verify HUD and canvas stay consistent

## Workflow follow-up

- Archive the change after review with `openspec-archive-change`.
