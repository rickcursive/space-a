# Tasks

## 1. Tutorial tile tap commits on the first tap

- [ ] 1.1 In `src/Main.elm`, make the tile-targeting tutorial steps commit their action from a `TapTile` on the accepted tile without requiring `model.hovered == Just world` (path step: queue the one move along the script; laser target steps: keep the armed laser commit; scan target step: queue the path plus `Scan` when `scanTargetFits`), and verify with `devenv test` that a `TapTile` on the highlighted tile with no preceding `HoverTile` queues the action and advances the step
- [ ] 1.2 Add tutorial tests in `tests/GameTest.elm` covering first-tap commit on a path step with no hover (queue gets one move, step advances and the queue cue/dialogue follows) and verify they fail before 1.1 and pass after it via `devenv test`

## 2. Off-target tutorial taps are ignored

- [ ] 2.1 In `src/Main.elm`, make `tutorialAllows` reject any `TapTile` that is not on the step's accepted tile during the path, laser target and scan target steps, so `tapTile`'s preview branch never runs and `hovered` is unchanged; verify with `devenv test` that a wrong-tile tap leaves `hovered`, the queue and the tutorial step unchanged
- [ ] 2.2 Add a tutorial test in `tests/GameTest.elm` that taps a non-accepted tile during the path step with no hover and asserts `hovered == Nothing` (no preview or target marker), empty queue and unchanged step; verify via `devenv test`
- [ ] 2.3 Ensure the tutorial frame view sends no hover path or target marker for a tutorial tile tap (`interactive`/`hoverPath`/`target`), verified by a `drawView` assertion in the new test via `devenv test`

## 3. Verify the whole flow

- [ ] 3.1 Run `devenv test` (all existing tutorial, tile-navigation and mouse-hover tests still pass alongside the new ones) and `devenv shell --no-tui -- build` (build succeeds)
