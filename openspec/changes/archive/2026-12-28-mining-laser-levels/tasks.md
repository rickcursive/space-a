# Tasks

## 1. Laser upgrade track

- [x] 1.1 Add `MiningLaser` to `UpgradeTrack`, a `laser : Int` field to `Upgrades` (level 0 in `noUpgrades`), and wire `upgradeLevel`, `upgradeMaxLevel` (4), `setUpgradeLevel`, `upgradeTrackId` (`"laser"`), `upgradeTracks`; verify the project builds with `devenv shell --no-tui -- build`
- [x] 1.2 Give `MiningLaser` the scanner price table (5, 15, 40, 100) in `upgradeCost` and add the `"upgrade:laser"` screen action routed to `buyUpgrade MiningLaser`; verify new tests cover prices, the level-4 max and the disabled buy without parts
- [x] 1.3 Persist the laser level in `upgradesEncoder` and decode it with default 0 in `upgradesDecoder`; verify a round-trip save test and an old-save-without-laser decode test pass

## 2. Laser range rules

- [x] 2.1 Add `laserRange` (`1 + laser level`) and a within-range Manhattan predicate beside `scannerRadius`; verify tests cover range 1 to 5 for levels 0 to 4
- [x] 2.2 Rewrite `laserWithEvents` to fire only for a mineable tile within `laserRange` and return no event otherwise; verify tests cover an in-range hit firing and an out-of-range `Laser` (bumped move) producing no cue, no cycle and no yield
- [x] 2.3 Widen `laserCommit`'s candidate firing tiles from the four neighbours to the reachable tiles inside the range diamond around the target; verify the existing commit tests pass at level 0 and a level-1 test commits from two tiles away
- [x] 2.4 Widen `lastSlotLaserTarget` to the nearest known mineable tile within range of the queue end; verify the last-slot tests pass at level 0 and a level-1 test queues from range
- [x] 2.5 Gate the armed-laser hover mark on a successful `laserCommit`; verify the hover marker test for an unreachable target shows no mark

## 3. Station screen row

- [x] 3.1 Add the laser row: map `laser` in `rowKind`, give it no gauge in `makeRow`, and draw the laser icon for the row kind in `src/port.js`; verify the station row tests show the laser row with `0/4`, a 5 scrap pill and `MAX` at level 4
- [x] 3.2 Update the station row-count assertions (4 -> 5), the shared-column check and the fitting tests for the extra row; verify `devenv test` passes

## 4. Verification

- [x] 4.1 Run `devenv test` and `devenv shell --no-tui -- build`; verify both pass and the outline/clickable tests still hold at level 0 with a new level-1 outline case

## Workflow follow-up

- Sync the delta specs into `openspec/specs/` and archive the change with `openspec-archive-change`; commit code, synced specs and archived change together.
