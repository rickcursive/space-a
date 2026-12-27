# Tasks

## 1. Pickup log state and recording in Elm

- [ ] 1.1 In `src/Main.elm`, add `type alias PickupLogEntry = { resource : Resource, amount : Int, age : Float }`, `logCap = 5`, `logDuration = 4000`, `logFade = 1000`, and `log : List PickupLogEntry` on `Model` (empty in `init` and `startRun`, not in `SavedRun`); verify `devenv shell --no-tui -- build` succeeds and existing tests pass with `devenv test`.
- [ ] 1.2 In `moveWithEvents`, prepend the pickup entry (`resource`, `pickupAmount resource`, `age = 0`) for `Salvage Fuel` and `Salvage Oxygen` and cap the list at `logCap`; verify with tests in `tests/GameTest.elm` that a fuel pickup logs `{ resource = Fuel, amount = 8 }`, an oxygen pickup logs `{ resource = Oxygen, amount = 2 }`, newest is first, and a sixth pickup drops the oldest (`devenv test`).
- [ ] 1.3 Add `advanceLog : Float -> Model -> Model` (adds `dt` to each `age`, drops entries with `age >= logDuration`) and call it from `stepFrame`; verify tests that an entry is still present before 4000 ms, removed at or after 4000 ms, and that pickups resolved by `resolve`/`submit` without frames stay in the log unchanged until frames advance (`devenv test`).
- [ ] 1.4 Extend `FrameView` with `log : List { resource : String, amount : Int, alpha : Float }` filled by `drawView` (resource from `resourceName`, `alpha = clamp 0 1 ((logDuration - age) / logFade)`), and include a non-empty log in `FrameView.animating` and in `isIdleFrame` so frames keep being requested while an entry is visible and stop once the log is empty; verify with tests that the payload has the entries in order with alpha 1 during the hold, a value between 0 and 1 in the last second, `animating` stays true until the entry expires, and `isIdleFrame` reports idle afterwards (`devenv test`).
- [ ] 1.5 Verify in tests that starting a new run (`startRun`/`PLAY AGAIN`) clears the log and that `encodeSave` output contains no log field (saved/restored runs have an empty log), and that a restored run with an empty log still builds the frame payload (`devenv test`).

## 2. Canvas rendering of the pickup log

- [ ] 2.1 In `src/port.js`, add `drawPickupLog(world, frame)` that draws nothing when `frame.log` is empty, otherwise a bordered panel (same panel style as the minimap) at the top-left of the world area, below the debug panel when shown, with one `CHAR_H + 3` row per entry, newest first, text `+8 FUEL` in the fuel colour or `+2 O2` in the oxygen colour, each row drawn with `ctx.globalAlpha = entry.alpha` (reset to 1 after); verify `devenv shell --no-tui -- build`.
- [ ] 2.2 Call `drawPickupLog` in the `draw` subscriber after `drawMinimap` and before `drawScreen`/`drawMapOverlay` (and not in the dialogue branch before the HUD, so it is drawn on every screen that draws the world), leaving `hudLayout`, `lastHud` and pointer routing untouched; verify `devenv shell --no-tui -- build`, then check manually in `devenv shell --no-tui -- dev` that pickups appear top-left, stay about 4 seconds, fade in the last second, sit clear of the minimap and debug panel, and that clicking over the log still taps the tile beneath it.

## 3. Verification

- [ ] 3.1 Run `devenv test` and `devenv shell --no-tui -- build` and confirm both succeed; manually exercise the flow in `devenv shell --no-tui -- dev`: pick up a fuel and an oxygen salvage in one turn (both entries appear, newest on top), watch them hold and fade after the turn ends, start a new run (log empty), and reload/continue a saved run (log empty).

## Workflow follow-up

- Archive the change after review: sync the delta specs into `openspec/specs/` and commit code, synced specs and archived change together in one Conventional Commit (`feat(game): ...`).
