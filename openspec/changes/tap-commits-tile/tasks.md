# Tasks

## 1. Unify the tile-commit path

- [ ] 1.1 In `src/Main.elm`, simplify `tapTile` so a tap on a reachable tile appends the path (plus the armed ability, then disarms) without checking `model.hovered == Just world`; remove the `tutorialTileTarget` branch and the `hovered = Just world` writes in the non-armed and `laserArmed` fallback branches, so a tap never sets `hovered`; verify `elm make src/Main.elm` compiles
- [ ] 1.2 Remove the tutorial-only tile commit helpers `tutorialTileTarget`, `commitTutorialTile` and `queueTutorialPath` from `src/Main.elm` (the tutorial keeps its `tutorialAllows` tap gating), and verify no references remain (`fs_search` for each name) and the build compiles
- [ ] 1.3 Make the ship-tile tap with an empty queue and no armed ability return the model unchanged (no hover write), keeping `commitArmed` for the armed case; verify with the navigation tests for the ship tile

## 2. Update navigation, ability and execution tests for single-tap commits

- [ ] 2.1 Replace the "first tap previews, second tap appends" test in `tests/GameTest.elm` with a test that one tap on a reachable tile appends the path and leaves `hovered` unchanged; update the tests that double-tap (`tapAt (tapAt m target) target`) to a single tap and drop the `tapAt (tapAt` helper pattern; verify `devenv test` passes
- [ ] 2.2 Update the tests asserting `hovered` after a tap (ship-tile tap clears hover, unreachable/distant tap sets hover, committed-path stays hovered, taps after the game ends) to the new behaviour: taps never change `hovered`; verify `devenv test` passes
- [ ] 2.3 Add a test that a tap on a reachable tile commits with no prior hover and a tap on a different tile commits that tile directly (no preview-tap step), and that mouse hover (`HoverTile`) still previews the path/target/armed marker; verify `devenv test` passes
- [ ] 2.4 Update the tutorial tests for tile targeting (first-tap commit, off-target tap, hover still works) to reflect the shared commit path and confirm the guided tap still queues the action and advances the step; verify `devenv test` passes

## 3. Integration check

- [ ] 3.1 Run `devenv test` and `devenv shell --no-tui -- build`; confirm the suite passes and the build succeeds
- [ ] 3.2 Run `openspec validate --specs` and `openspec validate tap-commits-tile`; confirm no errors

## Workflow follow-up

- Archive the change after review and implementation, syncing the tile-navigation, tutorial and canvas-hud deltas in the same commit.
