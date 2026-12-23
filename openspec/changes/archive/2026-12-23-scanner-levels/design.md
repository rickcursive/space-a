# Design

## Context

See `proposal.md` - Why. Current state in the worktree:

- `Upgrades` (`src/Main.elm:935`) is `{ fuelTank, oxygenTank, actionSlots : Int }`
  with `noUpgrades`, `UpgradeTrack = FuelTank | OxygenTank | ActionSlots`,
  per-track `upgradeMaxLevel`, `upgradeLevel`, `setUpgradeLevel`,
  `upgradeTrackName`, `upgradeTrackId`, `upgradeEffect`, `upgradeTracks`
  (`:1108`), and one shared `upgradeCost level = 3 * 2 ^ level` (`:1037`).
- `stationRows` (`:1113`) builds `UpgradeRowView` for `upgradeTracks`; the station
  panel layout already sizes to the row list (`stationLayout` `:1193`).
  Screen dispatch and save-persist dispatch each match
  `"upgrade:fuel-tank" | "upgrade:oxygen-tank" | "upgrade:action-slots"`
  explicitly (`:4008` and `:2793`).
- The save payload encodes `upgrades` via `upgradesEncoder` (`:2445`) and decodes
  it with `JD.map3 Upgrades` in `upgradesDecoder` (`:2645`), under
  `saveVersion = 1` (wrong version -> save ignored).
- `Scan` in `stepWithEvents` (`:2931`) unions `neighbours model.ship` into
  `known`. `neighbours` (`:2896`) is the 8-tile 3x3 ring excluding the ship.
  `neighbours startCoord` also renders the pre-scan ring in `init` (`:2183`).
- `scanTargetFits` (`:1917`) requires the target tile be unseen and fit the
  turn budget; it does not depend on scan radius. Tutorial scan-step checks use
  the same helper.

## Goals / Non-Goals

**Goals:**
- Scanner level stored with the existing upgrades, rendered by the existing
  station row UI with no `port.js` changes.
- One scanner radius helper used by the `Scan` step; per-track upgrade cost.
- Existing saves keep loading with the scanner at its starting level.

**Non-Goals:**
- Changing what makes a tile a valid scan target (`scanTargetFits`) or the
  starting pre-scan ring.
- Changing the scan animation/ring cue in `port.js`.
- Changing prices or maxima for the other three tracks.

## Decisions

- **Representation.** Extend `Upgrades` with `scanner : Int`, stored 0-based
  like the other tracks (starting value 0, max 3); displayed level is
  `scanner + 1` so the UI shows `1/4` .. `4/4`. `scannerLevel = upgrades.scanner + 1`
  and `scannerRadius model = scannerLevel + 1` (so 2..5). Alternative: store the
  1-based level directly. Rejected: every other track is 0-based and
  `upgradeCost level`/`canBuyUpgrade`/`setUpgradeLevel` index on it; keeping
  one convention avoids special cases in the shared purchase code.
  `UpgradeTrack` gains `Scanner`; `scannerMax = 3`, `scannerGain = 1`.
  `noUpgrades.scanner = 0`; `startRun` already resets `upgrades = noUpgrades`.

- **Per-track price.** Replace `upgradeCost : Int -> Int` with
  `upgradeCost : UpgradeTrack -> Int -> Int`: `Scanner -> case level of 0 -> 5;
  1 -> 15; _ -> 40`, other tracks unchanged `3 * 2 ^ level`. `canBuyUpgrade`,
  `buyUpgrade` and `stationRows` pass the track. Alternative: keep a global
  cost function and special-case scanner in `stationRows`. Rejected: `buyUpgrade`
  and `canBuyUpgrade` must charge the same price the row displays.

- **Station row.** Name `"Scanner"`, id `"scanner"` (so `"upgrade:scanner"`),
  effect text `"+1 RADIUS"` (at max `"MAX"`), level shown as `level + 1` with
  `maxLevel = 4`. `UpgradeRowView.level` needs the displayed 1-based value only
  for the scanner; keep the other tracks as-is by computing display level in
  `stationRows` per track. Simpler: since only the scanner is 1-based, add a
  helper `upgradeDisplayLevel track level = if track == Scanner then level + 1
  else level` and use it for the row's `level`; purchase logic still uses the
  stored 0-based level. `stationLayout` already adapts to any row count.

- **Reveal helper.** Add `scanReveal : Int -> Coord -> Set ( Int, Int )`:
  `(c.x + dx, c.y + dy)` for `dx`/`dy` such that `|dx| + |dy| <= radius` and
  not both zero. Use it in `Scan` with `radius = scannerRadius model`
  (`scanner + 2`). Keep `neighbours` for the fixed 8-tile pre-scan ring in
  `init` (spec "Starting ring is pre-scanned" is unchanged). Alternative:
  replace `neighbours` everywhere. Rejected: the pre-scan ring is specified as
  the eight neighbours at start regardless of scanner level, and the scanner
  starts at level 1 whose diamond already includes those eight.

- **Save tolerance.** Add `"scanner"` to `upgradesEncoder`. In
  `upgradesDecoder`, use `JD.optional (JD.field "scanner" JD.int) 0` (or
  `JD.maybe` + default) so an existing `saveVersion = 1` save without the field
  decodes with scanner at level 1. Do NOT bump `saveVersion`; a version bump
  would discard every existing run's save. Alternative: bump to 2 with a
  migration branch. Rejected: unnecessary, the field defaults cleanly.

- **Dispatch and persistence.** Add `Scanner` arms to `upgradeTrackName`,
  `upgradeTrackId`, `upgradeEffect`, `upgradeMaxLevel`, `upgradeLevel`,
  `setUpgradeLevel`, `upgradeTracks`; add `"upgrade:scanner" -> buyUpgrade Scanner`
  in `updateScreen` and `"upgrade:scanner" -> upgradeSaved before after` in the
  save-persist matcher. Because `upgradeSaved` compares `before.upgrades /= after.upgrades`,
  a scanner buy saves the run with no extra logic.

## Risks / Trade-offs

- [Existing tests use record literals `{ fuelTank = ..., oxygenTank = ...,
  actionSlots = ... }`] -> Adding `scanner` to `Upgrades` makes those literals a
  compile error; update them (tests at `tests/GameTest.elm:1280`, `:1296`,
  `:1398`, `:1430`, `:1453`, `:1471`, `:5231` and similar) to include `scanner`,
  or switch them to record update form `{ noUpgrades | ... }`.
- [Old save without scanner loads at level 1, not 0] -> The decoder default is
  stored `0`, which displays as level `1`; test that a save JSON missing
  `"scanner"` restores `upgradeLevel Scanner == 0` (radius 2).
- [Diamond at level 1 is bigger than the old ring] -> Intended (agreed: level 1
  is a superset of today's 8-neighbour ring); existing test "scan reveals the 8
  neighbours" still passes because the 8 ring is contained, and new tests assert
  the 12-tile / 24 / 40 / 60 counts.
- [Station panel height with a fourth row on short windows] -> `stationLayout`
  already tries tiers and collapses effect text; the fourth row is one more
  `rowsH`. Verify manual visual check at small window sizes remains acceptable.
- [Per-track cost call sites missed] -> Search `upgradeCost` after the change;
  the test `List.map upgradeCost [0..4]` becomes `List.map (upgradeCost FuelTank)`.

## Migration Plan

1. Extend `Upgrades`/`UpgradeTrack`/constants and per-track `upgradeCost`;
   update `stationRows`, station/persist dispatch, save encoder/decoder.
2. Add `scannerLevel`/`scannerRadius`/`scanReveal`; switch `Scan` to
   `scanReveal (scannerRadius model) model.ship`.
3. Update existing test record literals and `upgradeCost` calls; add scanner
   tests (prices, reveal counts, max/gating, station row, old-save default).
4. `devenv test` and `devenv shell --no-tui -- build`; sync specs on archive.

Rollback: single commit; saves without the field still load.
