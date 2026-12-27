# Proposal

## Why

The scanner is the only upgrade track whose displayed level is 1-based: the stored value is already 0-based like every other track, yet the station row shows `1/4` at the start and hides one purchasable step. Showing the scanner at level 0 like the other tracks makes its progression consistent and gives it four purchases (levels 0 to 4).

## What Changes

- The scanner track's **displayed level starts at 0** and its maximum level is 4, shown as `0/4` .. `4/4`, with no 1-based offset in the station row. Every track is now 0-based in both storage and display.
- The scanner **radius is `level + 1`** with the new level scale: 1 at level 0 (the 4 cardinal neighbours), 2 at level 1 (12 tiles), 3 at level 2 (24), 4 at level 3 (40) and 5 at level 4 (60). Level 4 keeps the current maximum radius; a level-0 scan no longer reveals the diagonal neighbours.
- The scanner **price table becomes 5, 15, 40 and 100 parts** for buying level 1, 2, 3 and 4 from levels 0, 1, 2 and 3.
- **Saves stay compatible**: no save-version bump. The stored scanner value is unchanged, so an existing save loads with the same stored value now shown as its 0-based level (a run saved at the old displayed level 1 loads at level 0 and scans radius 1).
- A new run still resets the scanner to its starting level, now level 0.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `ship-upgrades`: the scanner track starts at level 0 with maximum level 4, radius `level + 1`, and prices 5, 15, 40 and 100 for its four purchases.
- `fog-of-war`: the scan diamond radius listed by scanner level shifts to 1..5 for levels 0..4.
- `station-hub`: the scanner upgrade row shows `0/4` at the starting level with its 5-part first price.

## Impact

- `src/Main.elm`: `scannerMax = 4`; `scannerLevel model = model.upgrades.scanner`; `scannerRadius` stays `1 + scannerLevel`; `upgradeCost Scanner` gains the level-3 price 100; drop the scanner-only 1-based offset (`upgradeLevelBase`) so `stationRows` uses the stored level and max directly for every track; no change to `Upgrades` fields, save encoder/decoder or `saveVersion`.
- `tests/GameTest.elm`: update scanner reveal counts and ring assertions, scanner price, row and purchase tests, and the pre-scanner-save test wording if needed; the default scan (level 0) now reveals 4 tiles.
- `openspec/specs/ship-upgrades/spec.md`, `openspec/specs/fog-of-war/spec.md` and `openspec/specs/station-hub/spec.md`: synced on archive.
