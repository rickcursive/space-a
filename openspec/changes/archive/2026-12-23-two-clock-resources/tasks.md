# Tasks

## 1. Tuning constants

- [x] 1.1 In `src/Main.elm`, set `startFuel = 42`, `startOxygen = 8`, and replace `salvageAmount` with `fuelPickupAmount = 8` and `oxygenPickupAmount = 2` plus a `pickupAmount : Resource -> Int` helper. Verify: `devenv test` compiles (tests referencing `salvageAmount` may need step 4 updates).

## 2. Rules: two clocks and stall

- [x] 2.1 Change `tick` to reduce only `oxygen` by 1, leaving fuel unchanged. Verify: update the `world tick` tests in `tests/GameTest.elm` (`tick` leaves fuel, oxygen drops by 1) and run `devenv test`.
- [x] 2.2 Charge 1 fuel on a successful move in `moveWithEvents` (clamped at 0) before applying any pickup amount; keep `Scan` and blocked moves fuel-free. Verify: add tests that a move reduces fuel by 1, a blocked move and `Scan` leave fuel unchanged.
- [x] 2.3 Add the zero-fuel stall: when `fuel <= 0` before a passable move, the ship stays put, no fuel is spent, the target is not revealed, and a `Stalled target` event is emitted; map it to a `StallPhase target` like `BumpPhase` in phase/event handling. Verify: add tests that a move at 0 fuel does not change `ship` or fuel, and that the run is lost at the tick away from the station.
- [x] 2.4 Keep docking safe at 0 fuel: a stalled move that leaves the ship on the station tile docks without loss. Verify: add a test with `fuel = 0` on the ship next to the station and a queued move into the station tile plus a docking check of `screen == ScreenStation` and `status == Playing`.

## 3. Corridor salvage schedule

- [x] 3.1 Re-derive `scheduledAt` for fuel-per-move and oxygen-per-turn: fuel at `p = startFuel + i*fuelPickupAmount`, oxygen at turn positions `maxActions*(t-1)+2` for `t = startOxygen + i*oxygenPickupAmount`, station tile never scheduled; update the `maxActions < 2` fallback branch the same way. Verify: update the corridor schedule tests (positions for the new constants) and add a full-pace crossing test that simulates 1 fuel per move and 1 oxygen per turn and reaches the station for lengths `[1, 2, 16, 42, 43, 50, 100, 500]`.
- [x] 3.2 Confirm no scheduled salvage appears on the 16-tile default corridor with the new constants. Verify: test that `corridorSalvage 16 == []`.

## 4. HUD and cues

- [x] 4.1 Add `maxFuel` and `maxOxygen` to the HUD payload and make `src/port.js` `drawGauge` fill proportionally (`value <= 0 ? 0 : max(1, ceil(cells * value / maxValue))`). Verify: update/add Elm tests asserting the payload carries `startFuel`/`startOxygen`, and check the drawn layout still exposes the gauge fields.
- [x] 4.2 Carry the pickup amount in the salvage cue (`amount : Int` from `pickupAmount`) and make `drawSalvageCue` draw `"+" + cue.amount`; set `fuelFlash` to false on `TickPhase` (tick flashes oxygen only). Verify: add tests that the `SalvagePhase` cue for fuel carries `8` and for oxygen `2`, and that the `TickPhase` cue sets oxygen flash only.
- [x] 4.3 Add a stall cue at the ship for `StallPhase` (nudge plus a rising `NO FUEL` label in `src/port.js`; no debris flash). Verify: add a test that a stall phase emits a `"stall"` cue payload with the ship's screen position.

## 5. Copy, tests and build

- [x] 5.1 Update the `HOW TO PLAY` panel lines in `drawView` to state oxygen drains every turn and fuel drains every move. Verify: the existing help-panel test passes with the updated copy; no test asserts old wording.
- [x] 5.2 Update remaining `tests/GameTest.elm` expectations that assume both resources drain per tick or `salvageAmount`: tick tests, partial-queue test, docking tests, pickup tests, full-pace corridor walk, and HUD payload tests. Verify: `devenv test` passes.
- [x] 5.3 Build the project. Verify: `devenv shell --no-tui -- build` succeeds and `openspec validate --change two-clock-resources` passes.
