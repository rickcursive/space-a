# Tasks

## 1. Collapse the tile resolver

- [x] 1.1 In `src/Main.elm`, add the `ringTileAt seed c` branch to `tileAtWithIndex` after the `startCoord` check and before the corridor dict lookup, so it resolves station -> start -> ring -> corridor -> `seededTile`; verify `devenv shell --no-tui -- build` succeeds.
- [x] 1.2 In `src/Main.elm`, rewrite `tileAtWith path seed c` to build the corridor index from `path` and call `tileAtWithIndex`, and `tileAt seed c` to call `tileAtWith (corridor seed) seed c`, removing their duplicated rule bodies; verify `devenv shell --no-tui -- build` succeeds and `corridorIndexIn` is no longer used by tile resolution.

## 2. Tests target the model's resolver

- [x] 2.1 In `tests/GameTest.elm`, add a test that for a spread of seeds (at least `[ 0, 7, 37, 42, 1581, 3906, -5 ]`) the model's own lookup (`tileAtWithIndex m.corridorIndex m.seed` for `m = init seed`) yields exactly one `Salvage Fuel`, one `Salvage Oxygen` and six `Empty` tiles on the eight ring cells, all non-blocking; verify `devenv test` passes.
- [x] 2.2 Run `devenv test` and fix any fixture that probed a ring cell assuming a seeded tile (`firstClear`, `firstTile`, `findDetour`, known-debris outline tests) so they use tiles outside the starting ring; verify all tests pass.

## 3. Integration check

- [x] 3.1 Verify with `devenv test` and `devenv shell --no-tui -- build` that the full suite passes and the build succeeds, and that `src/Main.elm` contains exactly one tile resolution rule (ring branch only in `tileAtWithIndex`).

## Workflow follow-up

- Archive the change after review, syncing the main specs only if any delta exists (this change is `skip_specs: true`).
