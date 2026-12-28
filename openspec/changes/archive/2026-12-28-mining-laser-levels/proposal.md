# Proposal

## Why

The mining laser is currently a fixed adjacent-only ability: its yield check hard-codes Manhattan distance 1 and the queue commit always walks to a tile next to the target. The player has no way to extend that reach, so mining deeper tiles always costs a move per tile. At the same time a queued `Laser` whose approach move is bumped by an obstacle still fires from too far away, playing the beam cue and spending an action slot while yielding nothing. Introducing upgradeable laser levels fixes both: range becomes a stat bought at the station, and an out-of-range shot no longer fires at all.

## What Changes

- Add a **laser upgrade track** to the ship upgrades: levels 0 to 4 (maximum 4), starting at level 0 on every run, bought at the station with scrap for 5, 15, 40 and 100 (the scanner price table).
- Each laser level adds 1 to the laser's **range**: range = `1 + level` (1 at level 0, up to 5 at level 4), measured as a Manhattan diamond `|dx| + |dy| <= range` around the ship.
- **Commit rule** changes from "an adjacent tile is reachable" to "some tile within range of the target is reachable within the remaining budget": the path to that firing tile plus `Laser` is queued. The same widening applies to the last-slot laser shortcut and to the reachable outline / clickable ring.
- **Execution rule**: a queued `Laser` fires only when the target is a mineable tile within the current laser range of the ship. An out-of-range `Laser` (for example after a bumped move) does not fire at all: no laser cue, no cycle consumed, no yield.
- The station screen gains a **laser upgrade row** beside the scanner row, with the laser icon, its level against the maximum and a scrap price pill.
- Saved runs persist the laser level alongside the other upgrade tracks (older saves decode it as level 0).

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `mining`: laser range from the laser upgrade level; the "from an adjacent tile" requirement becomes "from within range"; out-of-range shots do not fire.
- `ship-upgrades`: new laser track (levels 0-4, prices 5/15/40/100, range gain, reset on new run).
- `station-hub`: laser upgrade row in the station screen body and its scenarios.
- `ability-bar`: armed laser commit and the `N - 1` laser shortcut use the laser range instead of adjacency.
- `tile-navigation`: the reachable outline, clickable mineable ring and direct mineable-tile click use the laser range instead of adjacency.
- `canvas-hud`: station panel row list and fitting scenarios include the laser row.

## Impact

- `src/Main.elm`: `Upgrades` / `UpgradeTrack` (add laser), `upgradeCost`, `upgradeMaxLevel`, `laserWithEvents` (range check, no event when out of range), `laserCommit`, `lastSlotLaserTarget`, `outlineCells`, hover mark, station row kind/sprite, `upgradesEncoder` / `upgradesDecoder`, `ScreenAction "upgrade:laser"`.
- `src/port.js`: station screen drawing of the laser row (icon, no gauge, like the scanner row).
- `tests/GameTest.elm`: station row count assertions (4 -> 5), laser commit/outline/last-slot tests, new range and out-of-range tests.
- Specs: `mining`, `ship-upgrades`, `station-hub`, `ability-bar`, `tile-navigation`, `canvas-hud`.
