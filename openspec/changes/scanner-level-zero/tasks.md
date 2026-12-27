# Tasks

## 1. Scanner level 0 in `src/Main.elm`

- [ ] 1.1 Set `scannerMax = 4`, make `scannerLevel model = model.upgrades.scanner` and keep `scannerRadius model = 1 + scannerLevel model`; delete `upgradeLevelBase` and use the stored `level` / `maxLevel` directly in `stationRows`; verify with `devenv shell --no-tui -- build`.
- [ ] 1.2 Add the level-3 scanner price arm in `upgradeCost Scanner` so the prices are 5, 15, 40 and 100 for levels 0, 1, 2 and 3; verify with `devenv test` that the scanner price test covers all four steps.

## 2. Scanner tests in `tests/GameTest.elm`

- [ ] 2.1 Update the reveal tests in `tests/GameTest.elm`: `scan reveals the 8 neighbours` (`:1452`) checks the level-0 radius-1 diamond (the 4 cardinal tiles `(4,0)`, `(6,0)`, `(5,-1)`, `(5,1)`); `scan reveals the diamond sized by scanner level` (`:1477`) expects counts `[ 4, 12, 24, 40, 60 ]` for stored `0..4`, checks `ringAtLevel1` at the default level 0 with distance-1 tiles (`( 5, -1 )`, `( 4, 0 )`, `( 5, 1 )`), and changes the membership checks to `( 5, -3 )` revealed when `scanner >= 2` and `( 5, -5 )` revealed when `scanner == 4`; verify with `devenv test`.
- [ ] 2.2 Update the scanner price, row and purchase tests: `scanner prices are 5, 15 and 40` (`:2588`) covers `[ 0, 1, 2, 3 ]` → `[ 5, 15, 40, 100 ]`; `scanner row shows its starting level and price` (`:2698`) expects level `0` of max `4` at cost 5; `buying scanner levels deducts 5, 15 and 40 and then stops` (`:2706`) performs four buys ending at stored `4`, parts `40` (from 200) and row `4/4` with cost 0 and disabled; `scanner buy is disabled without enough parts` (`:2728`, 4 parts) stays valid; verify with `devenv test`.
- [ ] 2.3 Check the pre-scanner-save test (`tests/GameTest.elm:6847`) still asserts stored `0` as the starting level and that a save round-trips the scanner level; verify with `devenv test`.

## 3. Verification

- [ ] 3.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify all tests pass and the build succeeds.
- [ ] 3.2 Run `openspec validate scanner-level-zero` and verify the change is valid.

## Workflow follow-up

- Sync the `ship-upgrades`, `fog-of-war` and `station-hub` delta specs into `openspec/specs/` and archive the change.
