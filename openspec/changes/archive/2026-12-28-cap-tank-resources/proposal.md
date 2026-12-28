# Proposal

## Why

Fuel and oxygen can currently grow past the ship's tank capacity: laser yields
add their full amount without checking the maximum, so a full tank can end up
holding more than its upgraded cap (and the HUD shows e.g. `50/46`). Tanks are
capped resources and should never report or hold more than their maximum.

## What Changes

- Fuel and oxygen are clamped to the ship's current tank capacity (starting
  amount plus owned tank upgrade levels) whenever they increase: laser yields
  on ice, and restoring a saved run whose stored values exceed the current
  maximum.
- A mining hit on ice only grants the room left in each tank; the gained
  amount shown by the floating gain, the pickup log and the flying sprite is
  the amount actually added (so a hit at full tank floats and logs nothing for
  that resource).
- Docking oxygen refill and station `REFUEL` keep filling to the maximum and
  never above it (already true; covered by the same cap).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ship-upgrades`: new requirement that current fuel and oxygen never exceed
  the ship's current tank maxima, including when a saved run is restored.
- `mining`: ice yields are capped by the remaining tank room, and mining
  feedback (floating gain, log, sprite flight) reports the actually gained
  amount.

## Impact

- `src/Main.elm`: laser yield application (`laserWithEvents`), the mining
  gain/log/cue payload derived from the yield, and run restore
  (`restoreRun` / save decoder).
- `tests/GameTest.elm`: new tests for capping yields, full-tank hits, cue/log
  amounts, and clamped restore.
- `openspec/specs/ship-upgrades/spec.md` and `openspec/specs/mining/spec.md`
  deltas synced on archive.
