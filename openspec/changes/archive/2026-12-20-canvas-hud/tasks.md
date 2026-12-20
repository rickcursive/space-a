# Tasks

## 1. Window-derived logical layout in Elm

- [x] 1.1 Keep `Model.viewport`/`Resize` and derive `logicalWidth = viewport.width // pixelScale`, `logicalHeight = viewport.height // pixelScale` with fixed `pixelScale = 3`, `hudHeight` (48), `tileSize` (16); change `gridSize` to use the world area height (`logicalHeight - hudHeight`) and verify `devenv test` passes with updated layout tests
- [x] 1.2 Add layout tests in `tests/GameTest.elm`: `gridSize` grows with the window and subtracts the HUD height, `viewportToWorld`/`worldToViewport` round-trip for edge tiles, and the ship tile maps to the world-area centre; verify with `devenv test`
- [x] 1.3 Update `DrawView` with `logicalWidth`, `logicalHeight`, `hudHeight`, `tileSize`, `scale` and backing-store `width`/`height` derived from `cols * tileSize` and `rows * tileSize + hudHeight`; verify `devenv shell --no-tui -- build` succeeds

## 2. Draw payload for HUD and menu

- [x] 2.1 Add `HudView` (fuel, oxygen, turn, status, queue labels, maxActions, action buttons with enabled flags, undo/submit enabled flags) and `MenuView` (anchor tile, ordered options with enabled flags) to the draw payload; verify with tests that enabled flags match `model.status`, queue length, and the menu state
- [x] 2.2 Replace the menu messages with semantic ports (`hudAction`, `menuAction`) and route the string labels to the existing messages (`AddAction`, `RemoveAction`, `Submit`, `MenuScan`, `MenuUndo`); verify with tests that each label produces the expected model change and unknown labels are ignored
- [x] 2.3 Remove `canvasRect` port, `GotCanvasRect`, `CanvasRect`, `Model.canvas`, and `menuPosition`; verify `devenv shell --no-tui -- build` succeeds and no references remain

## 3. Remove Elm DOM output

- [x] 3.1 Delete `view`, `viewMenu`, `viewMenuButton`, `menuButtonStyle`, `viewActionButton`, `menuButtons`, and all `Html.Styled`/`Css` imports; switch `main` to `Browser.document` with an empty body; remove `elm/html` and `rtfeldman/elm-css` from `elm.json` (and `elm-css` indirect deps if unused); verify `devenv shell --no-tui -- build` succeeds
- [x] 3.2 Update `index.html`: remove `#app`, set `html, body { margin: 0; height: 100%; overflow: hidden }`, center the canvas with flexbox, keep `image-rendering: pixelated`; verify in `devenv shell --no-tui -- dev` that no scrollbars appear at any window size

## 4. Canvas renderer: logical buffer, HUD, menu

- [x] 4.1 In `src/port.js`, set the canvas backing store from the payload size, CSS-size it to `width * scale` x `height * scale` (integer 3x), center it, and disable smoothing; verify tiles and text stay crisp and the map grows when the window is resized
- [x] 4.2 Draw the bottom HUD bar from the `hud` payload: embedded 5x7 bitmap font, segmented fuel/oxygen gauges, turn, status, queue slots, and pixel-style action/undo/submit buttons with enabled and disabled styles; verify in the dev server that every value updates after queuing, undoing, submitting, and on win/loss
- [x] 4.3 Draw the tile action menu beside its anchor tile inside the world area (flip and clamp), using the same pixel style and option enabled states; verify by opening it at world-area edges and near the HUD
- [x] 4.4 Keep world drawing above the HUD bar only (grid rows from the world area), and verify no tile is drawn under the HUD

## 5. Pointer routing in JS

- [x] 5.1 Implement logical-coordinate pointer mapping (CSS -> logical via canvas rect and scale) and route `pointermove`/`pointerleave` to `tileHover`: over HUD/menu controls send `null`, over the world area send the tile position
- [x] 5.2 Route `click` to `hudAction` on enabled HUD buttons, `menuAction` on enabled menu options, `tileTap` on world tiles, and ignore clicks on the HUD bar outside controls; verify disabled buttons do not change state
- [x] 5.3 Add a shared layout table in `port.js` used by both drawing and hit-testing; verify by clicking every button and checking the expected state change on mouse and touch emulation

## 6. Integration checks

- [x] 6.1 Play a full turn in the dev server: queue actions from the HUD, toggle interactive mode, preview and commit a path, open the menu, Scan, Undo, Submit; verify the HUD, menu, and world stay consistent and no scrollbars appear
- [x] 6.2 Run `devenv test` and `devenv shell --no-tui -- build`; verify all tests pass and the bundle builds
- [x] 6.3 Update `AGENTS.md` if the description of `src/Main.elm` (HUD) or `src/port.js` is no longer accurate, and verify `devenv test` still passes

## Workflow follow-up

- Archive the change after review with `openspec-archive-change`.
