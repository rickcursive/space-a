# Proposal

## Why

With one action slot left in the turn, arming a skill still costs a second
gesture: clicking Scan/Ping does not queue anything until the player also
clicks the queue-end tile, and Laser requires arming plus clicking an adjacent
mineable tile. When only one slot is free, there is no movement left to
combine with the skill, so the tile target is already the queue-end tile (or a
mineable tile next to it) and the extra click is pure friction.

## What Changes

- When the queue holds `N - 1` actions (exactly one action slot left) and the
  player activates a skill slot (`1` Scan, `2` Ping, `3` Laser — by click,
  tap, digit key or HUD button) whose skill has a valid action on the
  queue-end tile, that action SHALL be appended to the queue immediately and
  the skill SHALL not stay armed.
  - Scan and Ping are always valid on the queue-end tile; the queue gets one
    `Scan` or `Ping` at the queue end.
  - Laser is valid when a known mineable tile is adjacent to the queue-end
    tile; the queue gets `Laser` targeting that tile (deterministic pick when
    several are adjacent). With no adjacent known mineable tile Laser is not
    valid.
- When the skill has no valid target on the queue-end tile, or more than one
  slot is free, activating the slot arms/disarms the skill exactly as today.
- Clicking the already-armed skill's slot with one slot left still disarms it
  (the toggle is unchanged); the immediate queueing applies to arming a skill
  in that state, hovering or not.
- The tutorial keeps its arm-then-click script: while a tutorial is active the
  single-slot rule does not apply and activating a slot arms it as today, so
  the guided steps are unchanged.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `ability-bar`: modify "Arming a targeted ability" to exempt the
  single-remaining-slot case, and add a requirement "Single remaining slot
  queues the skill immediately" covering Scan, Ping, Laser, the invalid-target
  fallback to arming, and the toggle-disarm behaviour when the skill is
  already armed.
- `mining`: the Laser single-slot immediate queue targets a known mineable
  tile adjacent to the queue-end tile; add a scenario under "Laser targets a
  mineable tile from an adjacent tile" noting the last-slot path via the
  Laser slot activation.

## Impact

- `src/Main.elm`: `AbilitySlot` handling (`toggleArmed` / `toggleLaser` or a
  shared single-slot check) gains the immediate-queue branch; no changes to
  `reachableCells`, `pathActions`, the queue limit, execution or save format.
- `src/port.js`: no routing, hit-testing or drawing changes (the skill slots
  stay enabled when one slot is left).
- `tests/GameTest.elm`: new tests for Scan/Ping/Laser immediate queue with one
  slot left, fallback arming with no valid target, arming with two or more
  slots free unchanged, disarm toggle, and key/HUD slot inputs.
