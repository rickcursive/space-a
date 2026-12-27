# Tasks

## 1. Visible span of the glide

- [x] 1.1 In `src/Main.elm`, add `glideEndSteps : List Coord -> Set ( Int, Int ) -> Int` that walks the route (index 0..N) and returns `min N (k + 1)` for the largest `k` whose position has any cell of `stationCellsAt` in the known set (0 when none); add `Glide.endSteps` and populate it at the undock site; verify with a test that a route whose positions are all known gives `N`, a route that is visible only at the start gives 1, and a visible -> unseen -> visible -> unseen route ends after the later visible position
- [x] 1.2 Make `advanceGlide` compare elapsed against `toFloat glide.endSteps * moveDuration` so the glide ends after its last visible beat; verify with `devenv test` that the glide ends on the expected frame for that computed `endSteps` and that `glide` is cleared, input re-enabled, and `stationAnchor` stays the destination

## 2. Behaviour preservation and tests

- [x] 2.1 Verify with tests that ending early leaves the run state unchanged from a full glide: `stationAnchor` equals the destination, `cleared` holds the old footprint, `known` is unchanged (destination stays unseen), and fuel/oxygen/turn are unchanged
- [x] 2.2 Verify with tests that a fully visible route (every position's footprint known) still plays the full `N * moveDuration` glide and that `stationVisualAnchor` never indexes past `endSteps`
- [x] 2.3 Keep the existing glide tests (`tests/GameTest.elm`, glide group) passing unchanged; run `devenv test`

## 3. Integration checks

- [x] 3.1 Run `devenv shell --no-tui -- build` and confirm the build succeeds; no `src/port.js` change is expected
- [x] 3.2 Verify in the browser on a first undock that the station vanishes into fog after its last visible position and input unlocks promptly, and that a station already visible to the destination still glides the full path

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied, syncing `station-hub` and `fog-of-war` to the main specs.
