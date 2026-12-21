# Tasks

## 1. Spring camera state

- [x] 1.1 In `src/Main.elm`, replace `pan : Maybe Pan` and `panDuration` with `camPos : { x : Float, y : Float }` and `camVel : { x : Float, y : Float }` on `Model`, initialised to `startCoord` and zero velocity; update `init`/`startRun` so a new run resets the camera position and velocity. Verify with `devenv test`.
- [x] 1.2 Add the critically damped spring step (`ω = 14`) with the epsilon snap (`|camPos - target| < 0.001` → `camPos = target`, `camVel = 0`) and apply it in `stepFrame`; make `cameraFloat` return `camPos`. Verify with a test that the camera reaches the anchor exactly and `drawView.animating` is false once settled.
- [x] 1.3 Add `cameraSettled` and replace every `pan /= Nothing` check in `isIdleFrame` and `drawView.animating` with `not (cameraSettled …)`; remove the `Pan` type and the old pan advance from `stepFrame`. Verify with a test that a frame after the camera settles returns no draw command.

## 2. Dead zone and per-frame anchor

- [x] 2.1 Raise `deadZoneMargin` to `min 4 (cols // 2 - 1)` / `min 4 (rows // 2 - 1)`, clamped at 0; verify with a test that the margin is 4 on a default viewport and still clamped to 0 on a 0x0 viewport.
- [x] 2.2 Move `recenter` out of `startNextPhase` into `stepFrame` (after `advanceExec`) and compare the fractional ship position (`shipTileFloat`) against the anchor, setting `camera = model.ship` when it crosses; verify with a test that the anchor updates during a move tween before the move lands and does not change while inside the margin.
- [x] 2.3 Update `cameraTests` and the `runExecution` / `runUntilExecEnd` helpers in `tests/GameTest.elm` for the spring camera and `cameraSettled`; cover the 4-tile margin, a smooth non-snapping follow (`camFracY` between 0 and 1 mid-follow, no jump), settling to the ship's tile, and the coordinate round-trip / hover tests with a camera offset. Verify with `devenv test`.

## 3. Integration checks

- [x] 3.1 Verify `devenv shell --no-tui -- build` succeeds and `src/port.js` needs no change (camera fractions and ship screen coordinates still come from `drawView`).
- [x] 3.2 Verify `openspec validate smooth-camera-follow --strict` passes.

## Workflow follow-up

- Sync the `canvas-hud` delta into `openspec/specs/canvas-hud/spec.md` and archive the change.
