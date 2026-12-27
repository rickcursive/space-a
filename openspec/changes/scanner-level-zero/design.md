# Design

## Context

See proposal.md - Why. Current state in the worktree:

- `Upgrades` (`src/Main.elm:1045`) stores `scanner : Int` 0-based like the other tracks (`noUpgrades.scanner = 0`), with `scannerMax = 3` (`:1095`).
- `scannerLevel` (`:1168`) returns `1 + model.upgrades.scanner` and `scannerRadius` (`:1173`) returns `1 + scannerLevel model`, so the current radius is stored + 2 (2..5).
- `upgradeCost` (`:1178`) special-cases `Scanner` to 5 for level 0, 15 for level 1, 40 otherwise (`3 * 2 ^ level` for the other tracks).
- `upgradeLevelBase` (`:1271`) returns 1 for `Scanner` and 0 otherwise; `stationRows` (`:1286`) adds it to both `level` and `maxLevel`, so the scanner row displays `1/4` .. `4/4`.
- `upgradesEncoder` (`:2704`) writes the stored integer; `upgradesDecoder` (`:2905`) accepts a missing `"scanner"` as `0`; `saveVersion` is unchanged.
- Tests cover the reveal diamond sizes by stored value (`tests/GameTest.elm:1477`), the scanner prices (`:2588`), the scanner row start/levels (`:2698`, `:2706`, `:2728`), and the pre-scanner-save default (`:6847`).

## Goals / Non-Goals

**Goals:**
- The scanner row, radius and price table are all defined from the same 0-based level 0..4; no track has a display offset.
- The stored scanner value, save encoding and save version stay unchanged.
- Existing save files keep loading and keep their stored scanner value.

**Non-Goals:**
- Changing the scanner's effect text (`+1 RADIUS` / `MAX`) or the station panel layout.
- Changing `scanTargetFits` eligibility, the starting pre-scan ring or the scan animation cue.
- Changing prices, maxima or effects for fuel tank, oxygen tank and action slots.

## Decisions

- **Scanner max becomes 4 and drops the display offset.** Change `scannerMax = 3` to `4`; change `scannerLevel` to `model.upgrades.scanner`; keep `scannerRadius = 1 + scannerLevel`. Delete `upgradeLevelBase` and its use in `stationRows` (use `level` and `maxLevel` directly). Result: level 0 shows `0/4` and scans radius 1 (4 tiles); level 4 shows `4/4` and scans radius 5 (60 tiles). Alternative: keep a 1-based display offset and only change the start value. Rejected: it was the source of the inconsistency — the other three tracks already display the stored value directly.

- **Price table 5, 15, 40, 100.** Add the level-3 arm to `upgradeCost Scanner`: `0 -> 5; 1 -> 15; 2 -> 40; _ -> 100`. Indexed by the current stored level, so level 0 → 1 costs 5, 1 → 2 costs 15, 2 → 3 costs 40, 3 → 4 costs 100. Per user decision the 4th price is 100.

- **Save compatibility without a version bump.** The save field is the stored value; the old display offset was never persisted. A save made with the old code at old displayed level 1 (stored `0`) loads with stored `0` = new level 0, and its radius is now 1 instead of 2. `upgradesEncoder`/`upgradesDecoder` need no change; a save missing `"scanner"` still decodes to `0`, which is now the starting level. Alternative: bump `saveVersion` and migrate old stored values by subtracting one (rejected by user: saved runs would be discarded, and the stored value is already a valid level).

- **Pre-scanner-save test wording.** The existing test `a pre-scanner save decodes with the scanner at its starting level` (`tests/GameTest.elm:6847`) asserts stored `0` / starting level; it remains true and only its expectation of "level 1" wording in comments changes; no assertion change needed beyond the level meaning.

## Risks / Trade-offs

- [A level-0 scan reveals only 4 tiles now (no diagonals), weaker than before] → intended by user choice; the starting pre-scan ring still reveals the 8 neighbours at run start, and the radius-1 diamond is the documented base level. Existing test `scan reveals the 8 neighbours` at `tests/GameTest.elm:1452` will fail and must be updated to the level-1 (radius 2) diamond or the level-0 4-tile diamond.
- [A run saved with the old code carries its old stored scanner value over, so one more purchase is available for the same maximum radius] → intended: the old max stored 3 now displays `3/4` (radius 4) and the new level 4 costs 100 parts for radius 5; the stored value is preserved, never rewritten.

## Migration Plan

1. `src/Main.elm`: `scannerMax = 4`, `scannerLevel = model.upgrades.scanner`, scanner price arm 100, delete `upgradeLevelBase` and its use in `stationRows`.
2. `tests/GameTest.elm`: update reveal tests (`scan reveals the 8 neighbours`, `scan reveals the diamond sized by scanner level`), scanner price test, scanner row and purchase tests.
3. Run `devenv test` and `devenv shell --no-tui -- build`; sync specs on archive.

Rollback: single commit; saves unchanged so a revert loses only the new price/level mapping.
