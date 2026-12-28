# Tasks

## 1. Fix the ice oxygen yield

- [ ] 1.1 In `yieldFor`'s `Ice` branch (`src/Main.elm`), make later hits (`hitIndex >= 2`) return `oxygen = oxygenPickupAmount` (1) instead of `oxygenRoll`, and delete the now-unused `oxygenRoll` binding; verify `devenv test` compiles and `grep -n oxygenRoll src/Main.elm` returns nothing
- [ ] 1.2 Update the mining tests in `tests/GameTest.elm`: change "later non-exhausting ice hits roll fuel 1-4 and oxygen 0-1 with no scrap" (line 8207) to assert oxygen is exactly 1 on later non-exhausting ice hits while fuel stays 1-4 and part 0; verify `devenv test` passes
- [ ] 1.3 Update the pickup log tests in `tests/GameTest.elm`: replace "an ice hit with zero oxygen logs only the other resources" (line 8276) with a test asserting that the seed-42 ice at `(8,2)` on its third hit now logs fuel, oxygen and the exhaust scrap; verify `devenv test` passes

## 2. Integration check

- [ ] 2.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify both succeed with the new ice rule

## Workflow follow-up

- Archive the change after implementation is verified.
