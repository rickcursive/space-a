# Tasks

## 1. Scanner upgrade track and prices

- [x] 1.1 In `src/Main.elm` add `Scanner` to `UpgradeTrack` and `scanner : Int` to `Upgrades` (`noUpgrades` with `scanner = 0`); add `scannerMax = 3`, `scannerGain = 1`, and arms for `upgradeLevel`/`upgradeMaxLevel`/`setUpgradeLevel`/`upgradeTrackName` (`"Scanner"`)/`upgradeTrackId` (`"scanner"`)/`upgradeEffect` (`"+1 RADIUS"`)/`upgradeTracks`; verify `devenv shell --no-tui -- build` compiles and update test record literals/`noUpgrades` expectations in `tests/GameTest.elm`.
- [x] 1.2 Change `upgradeCost` to `UpgradeTrack -> Int -> Int` with the scanner table 5/15/40 and the other tracks kept at `3 * 2 ^ level`; pass the track in `canBuyUpgrade`, `buyUpgrade` and `stationRows`; add tests asserting scanner prices `[5, 15, 40]` at levels 0-2 and fuel tank still `[3, 6, 12, 24, 48]`, and verify `devenv test` passes.
- [x] 1.3 Show the scanner row's 1-based level in `stationRows` (display `level + 1` with `maxLevel = 4`) and add `Scanner` arms to screen dispatch (`"upgrade:scanner"`) and the save-persist matcher; verify with tests that the station screen lists the scanner row with `1/4` at start, buying raises it and deducts 5/15/40, and the buy is disabled at level 4 (`4/4`) or with too few parts.

## 2. Scanner reveal radius

- [x] 2.1 Add `scannerLevel` (`stored + 1`), `scannerRadius` (`level + 1`, i.e. stored + 2) and `scanReveal : Int -> Coord -> Set ( Int, Int )` producing the Manhattan diamond excluding the ship tile; switch the `Scan` branch of `stepWithEvents` to `scanReveal (scannerRadius model) model.ship`, keeping `neighbours` for the fixed pre-scan ring in `init`; verify with tests that a scan reveals 12 tiles at level 1, 24 at level 2, 40 at level 3, 60 at level 4, includes the 8 adjacent tiles at level 1, and leaves tiles beyond the radius unchanged.
- [x] 2.2 Verify existing scan/visibility/tutorial tests still pass (`devenv test`): scanning still marks revealed tiles visited permanently, the pre-scan ring is unchanged, and `scanTargetFits` eligibility is unaffected by scanner level.

## 3. Save tolerance

- [x] 3.1 Add `"scanner"` to `upgradesEncoder` and decode it optionally with default `0` in `upgradesDecoder` without bumping `saveVersion`; add tests that a save round-trips the scanner level and that a `saveVersion = 1` JSON missing `"scanner"` decodes with the scanner at level 1 (stored `0`), and verify `devenv test` passes.

## 4. Verification

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build` in the worktree; verify `openspec validate scanner-levels` passes and the station panel with four rows still lays out on a short window (manual browser check by the user).

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied, syncing `fog-of-war`, `ship-upgrades` and `station-hub` to the main specs.
