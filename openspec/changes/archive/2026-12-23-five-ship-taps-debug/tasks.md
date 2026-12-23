# Tasks

## 1. Ship-tap message and gesture logic in Elm

- [x] 1.1 In `src/Main.elm`, add port `shipTap : (Bool -> msg) -> Sub msg`, message constructor `ShipTap Bool`, wire `shipTap ShipTap` into `main` subscriptions, add `debugTaps : Int` to `Model` (init `0`), and add a helper that resets it in `startRun`; verify `devenv shell --no-tui -- build` succeeds
- [x] 1.2 In `update`, handle `ShipTap hit` before the `updateGame` fallback: on `ScreenPlaying`, a hit increments `debugTaps` and at five toggles `debug` and resets `debugTaps` to `0`; a miss resets `debugTaps` to `0`; on any other screen do nothing; return `(next, drawCmd next)`. Remove `cheatQueue`, `togglesDebug` and the special `Submit` branch in `updateGame`; verify `devenv shell --no-tui -- build` succeeds
- [x] 1.3 In `tests/GameTest.elm`, replace the `N,S,E,W` cheat tests in `debugTests` with gesture tests: four ship taps leave `debug` off, five toggle it on, five more toggle it off; a miss between taps resets the count; the gesture toggles during the starting dialogue, during a tutorial step/cue and while a turn is executing without changing `queue`, `hovered`, `armed`, `ship`, resources, `turn`, `tutorial` step or `dialogue` line; it is ignored on title, help, station and result screens; `startRun` resets the tap count; the `drawView` debug payload tests still pass; verify `devenv test` passes

## 2. Ship hit-test and port wiring in the renderer

- [x] 2.1 In `src/port.js`, add a `shipHit(f, pos)` check against the ship's 16x16 logical rect at `Math.floor(lastFrame.shipX)`, `Math.floor(lastFrame.shipY)` (only when no screen layout is active and the playing screen is shown), and in the canvas `click` handler send `app.ports.shipTap.send(hit)` for every click before the existing dialogue/screen/HUD/tile routing (clicks on `lastScreen` also send `false`); verify the existing dialogue, HUD, button and tile click paths are unchanged
- [x] 2.2 Verify in `devenv shell --no-tui -- dev` that five ship clicks toggle the debug panel on and off on the title-to-play path: during the starting dialogue, at a tutorial path step and cue, during turn execution and in normal play, and that a click on another tile or HUD button between ship clicks resets the gesture

## 3. Integration checks

- [x] 3.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests pass and the bundle builds with no Elm errors
- [x] 3.2 Verify `openspec validate five-ship-taps-debug --strict` passes

## Workflow follow-up

- Archive the change after review with `openspec-archive-change`, syncing `openspec/specs/debug-overlay/spec.md`.
- The in-flight `pure-elm-webgl-render` change must carry the ship-rect tap check into its Elm pointer routing and emit `ShipTap`.
