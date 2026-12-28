# Tasks

## 1. Cap yields at tank capacity

- [x] 1.1 In `src/Main.elm` `laserWithEvents`, cap `outcome.oxygen` and `outcome.fuel` to the remaining room (`max 0 (tankOxygen model - model.oxygen)` / `max 0 (tankFuel model - model.fuel)`), build an applied `MinedYield` (keeping `outcome.part`) and use it for the model update, `logYield` and the `Mined target ...` event; verify with tests that fuel/oxygen never exceed `tankFuel`/`tankOxygen` after an ice hit and the event's gains and log amounts are the capped values (or absent at full tank)
- [x] 1.2 Clamp stored `fuel`/`oxygen` to the maxima derived from the saved upgrades in `restoreRun`; verify with a test that a saved run with over-cap fuel/oxygen restores clamped to `tankFuel`/`tankOxygen`

## 2. Tests

- [x] 2.1 Add tests in `tests/GameTest.elm` covering: ice hit with partial room lands exactly at the maximum and reports the capped `+2 FUEL` style amount; hit at full tank changes no tank and floats/logs no fuel or oxygen; hit with room for oxygen only omits the fuel entry; exhausting hit at full tank still adds 1 scrap
- [x] 2.2 Run `devenv test` and `devenv shell --no-tui -- build` and verify all existing and new tests pass

## Workflow follow-up

- Archive the change after review and sync the `ship-upgrades` and `mining` specs.
