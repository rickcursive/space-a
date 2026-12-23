# Proposal

## Why

The `Scan` action always reveals the same 8-neighbour ring, so it stops being
useful as the ship travels farther from the station. Adding a scanner level
track gives salvage parts another progression sink at the station and lets the
player widen the scan over a run.

## What Changes

- **Scanner upgrade track.** A fourth run-scoped station upgrade track,
  `Scanner`, with 4 levels (1 to 4). Every run starts at level 1, and each
  level raises the scanner's tile radius by 1.
- **Diamond reveal shape.** Executing `Scan` reveals every tile whose Manhattan
  distance from the ship is at most `level + 1` (excluding the ship's own tile),
  marking them visited permanently. Level 1 reveals 12 tiles (`|dx| + |dy| <= 2`,
  a superset of today's 8-neighbour ring); level 2 reveals 24, level 3 reveals
  40, level 4 reveals 60. The starting pre-scan ring and scan target eligibility
  are unchanged.
- **Scanner prices.** Scanner upgrades use their own price table instead of the
  shared doubling formula: level 1 -> 2 costs 5 parts, 2 -> 3 costs 15, 3 -> 4
  costs 40. Fuel tank, oxygen tank and action slots keep `3 * 2 ^ level`.
- **Station screen shows a fourth upgrade row** for the scanner, with its
  level/max, `+1 RADIUS` effect and buy price, using the existing fit-to-screen
  row layout.
- **Saves tolerate the new upgrade field.** Existing saves without a scanner
  level restore at the starting level 1 instead of being rejected.

## Capabilities

### New Capabilities
<!-- None: scanner progression extends existing upgrade, station and fog behavior. -->

### Modified Capabilities
- `fog-of-war`: the scan reveal is a diamond whose radius grows with the
  scanner level instead of a fixed 8-neighbour ring.
- `ship-upgrades`: a fourth upgrade track (`Scanner`, levels 1-4, starting at
  level 1) with its own price steps, and the rule that non-scanner tracks keep
  the doubling price.
- `station-hub`: the station screen shows four upgrade rows, including the
  scanner row.

## Impact

- `src/Main.elm`: `Scanner` in `UpgradeTrack` and `Upgrades` (stored 0-based
  like the other tracks, displayed as level 1-4); per-track `upgradeCost`;
  scanner radius and diamond reveal helper replacing `neighbours` in the `Scan`
  step; `upgradeEffect`, `upgradeTracks`, station rows; `upgrade:scanner` in
  screen dispatch and save persistence; save encoder/decoder with a tolerant
  default for the missing field.
- `src/port.js`: no change expected; the station layout and rows come from the
  Elm payload, and the scan cue is a ship-tile animation.
- `tests/GameTest.elm`: scanner prices, reveal tiles per level, buy gating and
  max level, station row, and old-save decode default.
- `openspec/specs/`: synced main specs on archive.
