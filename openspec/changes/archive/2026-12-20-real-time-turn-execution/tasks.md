# Tasks

## 1. Camera anchor and dead-zone mapping

- [x] 1.1 Add `camera : Coord` to `Model` (initial `startCoord`); switch `viewportToWorld`, `worldToViewport`, `tileViewAt`, `bordersForCells`, preview paths, target and menu anchor in `drawView` from `model.ship` to `model.camera`, with the ship's screen position computed as `ship - camera + centre`; verify existing tests still pass with `devenv test` (camera == ship initially, so results are unchanged)
- [x] 1.2 Add a `deadZone : Model -> Coord` margin (2 tiles, clamped to at most half the visible columns/rows minus one) and a `pan` state (`panFrom`, `panTo`, `panElapsed`, `panDuration = 120`); after a move applies, if the ship leaves the dead zone, start a pan to re-centre on the ship; verify with tests that small moves keep the camera fixed, crossing the margin starts a pan, and the pan reaches the ship-centred tile after its duration
- [x] 1.3 Expose the fractional camera (tile + pan interpolation) in `DrawView` and update `port.js` to render tiles, overlays, target, menu and the ship from it instead of recomputing the centre from `cols`/`rows`; verify in the dev server that moving the ship within the dead zone leaves the world still and a pan shifts it smoothly
- [x] 1.4 Verify hit-testing and tile coordinate round-trips with the camera offset (tests: `viewportToWorld`/`worldToViewport` round-trip with camera ≠ ship; hover uses the camera tile)

## 2. Real-time executor and frame clock

- [x] 2.1 Add `port frame : (Float -> msg) -> Sub msg` in `src/Main.elm` and send `requestAnimationFrame` timestamps from `src/port.js`; wire `Frame Float` into `subscriptions` and `update`; verify `devenv shell --no-tui -- build` succeeds and the page still renders
- [x] 2.2 Add `stepWithEvents : Action -> Model -> (Model, List Event)` with `Event = Moved Coord Coord | Bumped Coord | Scanned | Salvaged Resource Int | Ticked`, keeping `step` as a wrapper that drops events; verify existing rule tests pass unchanged and new tests cover each event (bump on debris, salvage on fuel/oxygen, scan, move)
- [x] 2.3 Add `Exec` state (plan, current action, phase, elapsed, events) and `beginExecution : Model -> Model`; make `update Submit` start execution instead of resolving instantly, locking input while `exec /= Nothing`; verify with tests that `Submit` leaves the ship/queue rules to the executor, controls report disabled while executing, and tile input is ignored
- [x] 2.4 Advance the executor on `Frame Float`: run one action phase at a time (move tween 150 ms, bump 200 ms, scan 250 ms, salvage float 200 ms), skip remaining actions on docking, run `tick` as the final phase (200 ms), then `evaluate` and unlock input; verify with synthetic-frame tests that phases run in order, the tick runs last, a mid-queue docking skips remaining actions, and the final model equals `submit`/`resolve` + `tick`
- [x] 2.5 Guard against large frame gaps (clamp per-frame delta) and ensure frames only trigger a draw while executing or panning; verify idle frames do not redraw

## 3. Execution visuals and HUD progress

- [x] 3.1 Extend `DrawView` with the ship's fractional pixel position, the active phase/event and elapsed ms; render the move tween, bump nudge-and-return, scan ring over the 8 neighbours, salvage "+2" float and debris flash in `port.js`; verify in the dev server that each cue plays and clears after the turn
- [x] 3.2 Add gauge flash flags (salvage and tick) to the HUD view and render the flashes in `port.js`; verify with a test that a salvage sets the matching flash and a tick sets both
- [x] 3.3 Add queue progress to the HUD view (`queue` remaining labels and `activeSlot`); drain completed actions slot by slot and highlight the running one; verify with tests that the displayed queue shrinks as actions complete and the active slot tracks the current action
- [x] 3.4 Verify end-to-end in the dev server: submit a multi-action turn, see smooth moves, a bump into debris, a scan ring, a salvage pickup, gauge flashes on tick, the HUD queue draining, and the camera panning only when the ship leaves the dead zone

## 4. Integration checks

- [x] 4.1 Run `devenv test` and verify all existing and new tests pass, including final-state equivalence between timed execution and `submit`
- [x] 4.2 Run `devenv shell --no-tui -- build` and verify the build succeeds with no Elm errors
- [x] 4.3 Play the PoC scenario in the dev server: plan a queue, submit, observe real-time feedback, win by docking, and confirm a loss case still ends correctly

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Sync the main specs and archive together with the code in one Conventional Commit.
