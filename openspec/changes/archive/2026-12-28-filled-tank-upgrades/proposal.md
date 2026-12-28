# Proposal

## Why

Buying a fuel tank or oxygen tank level raises the tank's maximum but leaves the
current amount where it was, so a new tank level comes with empty headroom: buying
a level while the tank is full adds capacity the ship doesn't have any resource to
use. The new capacity should be delivered filled.

## What Changes

- Buying a fuel tank level raises current fuel along with the maximum by the same
  amount (the new level's +4 fuel), so a level bought at any fill level leaves the
  tank at its new maximum.
- Buying an oxygen tank level raises current oxygen along with the maximum by the
  same amount (the new level's +2 oxygen), likewise landing at the new maximum.
- Action slots and scanner upgrades keep their existing behaviour (they don't
  touch fuel or oxygen).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `ship-upgrades`: the tank upgrade requirement changes from "raises the maximum
  only" to "raises the maximum and fills the new slots": buying a tank level
  raises current fuel/oxygen by the level's gain, up to the new maximum. Other
  upgrade tracks leave fuel and oxygen unchanged.
- `canvas-hud`: the resource gauge requirement's "upgraded tank rescales the gauge"
  scenario reflects the new fill (buying a level while at 30 of 42 leaves 34 of 46).

## Impact

- `src/Main.elm`: `buyUpgrade` adds the tank gain to current fuel/oxygen when
  buying `FuelTank`/`OxygenTank`.
- `tests/GameTest.elm`: upgrade tests for the filled tanks (fuel 20 -> 24 of 46,
  oxygen 4 -> 6 of 10, at-full tanks land at the new max), plus the existing
  "buying leaves fuel untouched" test adjusted for the tank tracks.
- `openspec/specs/ship-upgrades/spec.md` and
  `openspec/specs/canvas-hud/spec.md` deltas synced on archive.
