# Tasks

## 1. Filled tank upgrades

- [x] 1.1 In `src/Main.elm` `buyUpgrade`, when the track is `FuelTank` set `fuel = model.fuel + fuelTankGain` and when `OxygenTank` set `oxygen = model.oxygen + oxygenTankGain` (added to the existing `upgrades`/`parts` record update; other tracks unchanged); verify with `devenv test`.
- [x] 1.2 In `tests/GameTest.elm` update the fuel tank and oxygen tank upgrade tests to expect filled tanks (fuel 20 of 42 -> 24 of 46; oxygen 4 of 8 -> 6 of 10), add a full-tank case (42 of 42 -> 46 of 46), update any other test asserting fuel/oxygen after a tank buy, and keep a test that action slots/scanner buys leave fuel and oxygen unchanged; verify with `devenv test`.
- [x] 1.3 Run `devenv shell --no-tui -- build` and `devenv test` to confirm the build and full test suite pass.
