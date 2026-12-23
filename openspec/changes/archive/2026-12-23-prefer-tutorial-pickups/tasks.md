# Tasks

## 1. Guided route ranking

- [x] 1.1 In `src/Main.elm` `tutorialRoute`'s `rank`, compare `pickupsVisited` before `stationDistance` so the order is longest route, most pending ring pickups, end closest to the station, earliest pickup step, path order; verify `devenv test` passes the existing tutorial tests.
- [x] 1.2 Update the `the guided route ends as close to the station as walkable and prefers a pending pickup` test in `tests/GameTest.elm` to expect more pending pickups before station distance; verify `devenv test` passes.
- [x] 1.3 Add a regression test in `tests/GameTest.elm` for pickups at top-left and bottom-left that expects the guided route to visit both in one turn (up, left, down, down); verify `devenv test` passes.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
