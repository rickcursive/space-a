# Tasks

## 1. Single-slot immediate queue for skills

- [x] 1.1 In `src/Main.elm` add the single-slot immediate-queue branch to the skill slot activation (`toggleArmed` for Scan/Ping and `toggleLaser` for Laser, both reached via `AbilitySlot`): after the already-armed disarm check and before arming, when `model.tutorial == Nothing` and `List.length model.queue == actionLimit model - 1`, queue `Scan`/`Ping` at the queue end, or one `Laser target` on the first known mineable cardinal neighbour of `queueOrigin model`, and clear `armed`; verify with `devenv test` covering the Scan and Ping cases from the `ability-bar` delta.
- [x] 1.2 Handle the Laser fallback and confirm the tutorial gate: with one slot left and no known mineable neighbour of the queue end, or with `model.tutorial /= Nothing`, fall through to arming as today; verify with tests that arming still happens in both cases and the tutorial laser slot still advances `TutorialLaserSlot` on `laserArmed`.
- [x] 1.3 Update existing tests in `tests/GameTest.elm` that arm a skill with `N - 1` queued actions and now expect immediate queueing or the tutorial gate; verify with `devenv test` passing all tests.
- [x] 1.4 Add tests for key and HUD slot inputs (`1`, `2`, `3`, HUD slot buttons) with one slot left, for the already-armed disarm toggle, and for Undo removing the immediately queued skill; verify with `devenv test`.
- [x] 1.5 Verify the full test suite and build pass with `devenv test` and `devenv shell --no-tui -- build`.
