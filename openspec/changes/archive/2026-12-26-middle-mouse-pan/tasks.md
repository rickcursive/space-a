# Tasks

## 1. Pan state and camera control in Elm

- [x] 1.1 In `src/Main.elm`, add `pan : Maybe { x : Float, y : Float }` and `followSuspended : Bool` to `Model` (init `Nothing` / `False`, reset in `startRun`), plus incoming ports `panStart : (() -> msg) -> Sub msg`, `panMove : ({ x : Float, y : Float } -> msg) -> Sub msg`, `panEnd : (() -> msg) -> Sub msg` and messages `PanStart`, `PanMove { x : Float, y : Float }`, `PanEnd`; verify `devenv shell --no-tui -- build` succeeds.
- [x] 1.2 Implement `update` handling: `PanStart` sets `pan = Just pos`, `followSuspended = True`, `hovered = Nothing`, `camVel = { 0, 0 }`; `PanMove` moves `camPos` by the logical pixel delta divided by `tileSize` and sets `camera = { x = round camPos.x, y = round camPos.y }`; `PanEnd` clears `pan`; ignore pan messages on `ScreenTitle` and `ScreenHelp`; verify with tests in `tests/GameTest.elm` that a drag right by 32 px moves `camera` and `camPos` two tiles, that hover is cleared, and that queue/ship/turn/resources are unchanged.
- [x] 1.3 Suspend `recenter` while `followSuspended` or `pan /= Nothing`, and clear `followSuspended` when a move action lands (ship position changes); verify with tests that frames after a pan do not re-centre, that a later move re-enables follow and the spring reaches the ship, and that a short pan with the ship still inside the dead zone keeps the panned camera.
- [x] 1.4 Verify with `devenv test` that existing camera and input tests still pass with the new model fields.

## 2. Middle-button drag input in `src/port.js`

- [x] 2.1 Add a `panning` flag and handlers: `mousedown` with `button === 1` calls `preventDefault()`; `pointerdown` with `button === 1` and `pointerType === "mouse"` ignores the title/help screens (last drawn screen kind) and otherwise captures the pointer, prevents default, and sends `panStart` with the logical pointer position; verify `devenv shell --no-tui -- build` and that no tile hover, tap or menu action is sent.
- [x] 2.2 While panning, `pointermove` sends `panMove` with the logical position instead of `tileHover`; `pointerup`, `pointercancel` and `lostpointercapture` send `panEnd` and clear the flag; ignore `auxclick`; verify with a mouse in `devenv shell --no-tui -- dev` that the view follows the pointer 1:1, the tile under the cursor stays under it, hover is cleared on pan start, and autoscroll does not appear.
- [x] 2.3 Verify panning works on the playing, station, result and dialogue screens and during turn execution, and is disabled on the title and help screens.

## 3. Integration checks

- [x] 3.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify no regressions in hover, tile tap, HUD buttons, menu buttons and screen buttons with the middle button unused.
- [x] 3.2 Check in the dev server that after a pan the next ship move eases the camera back to the ship without snapping, and that a short pan keeps the view when the ship moves inside the dead zone.

## Workflow follow-up

- Sync the `canvas-hud` and `tile-navigation` delta specs into `openspec/specs/` and archive the change.
