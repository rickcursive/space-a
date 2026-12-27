# Tasks

## 1. Scanner level 0 in `src/Main.elm`

- [x] 1.1 Set `scannerMax = 4`, make `scannerLevel model = model.upgrades.scanner` and `scannerRadius model = 2 + scannerLevel model`; delete `upgradeLevelBase` and use the stored `level` / `maxLevel` directly in `stationRows`; verify with `devenv shell --no-tui -- build`.
- [x] 1.2 Add the level-3 scanner price arm in `upgradeCost Scanner` so the prices are 5, 15, 40 and 100 for levels 0, 1, 2 and 3; verify with `devenv test` that the scanner price test covers all four steps.

## 2. Scanner tests in `tests/GameTest.elm`

- [x] 2.1 Update the reveal tests in `tests/GameTest.elm`: `scan reveals the 8 neighbours` (`:1452`) passes unchanged at level 0 (radius 2); `scan reveals the diamond sized by scanner level` (`:1477`) expects counts `[ 12, 24, 40, 60, 84 ]` for stored `0..4`, checks `ringAtLevel0` at the default level 0 with radius-2 tiles (`( 5, -1 )`, `( 4, 0 )`, `( 6, 1 )`), and changes the membership checks to `( 5, -3 )` revealed when `scanner >= 1`, `( 5, -5 )` revealed when `scanner >= 3` and `( 5, -6 )` revealed when `scanner == 4`; verify with `devenv test`.
- [x] 2.2 Update the scanner price, row and purchase tests: `scanner prices are 5, 15 and 40` (`:2588`) covers `[ 0, 1, 2, 3 ]` → `[ 5, 15, 40, 100 ]`; `scanner row shows its starting level and price` (`:2698`) expects level `0` of max `4` at cost 5; `buying scanner levels deducts 5, 15 and 40 and then stops` (`:2706`) performs four buys ending at stored `4`, parts `40` (from 200) and row `4/4` with cost 0 and disabled; `scanner buy is disabled without enough parts` (`:2728`, 4 parts) stays valid; verify with `devenv test`.
- [x] 2.3 Check the pre-scanner-save test (`tests/GameTest.elm:6847`) still asserts stored `0` as the starting level and that a save round-trips the scanner level; verify with `devenv test`.

## 3. Verification

- [x] 3.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests pass and the build succeeds.
- [x] 3.2 Run `openspec validate scanner-level-zero` and verify the change is valid.

## Workflow follow-up

- Sync the `ship-upgrades`, `fog-of-war` and `station-hub` delta specs into `openspec/specs/` and archive the change.
