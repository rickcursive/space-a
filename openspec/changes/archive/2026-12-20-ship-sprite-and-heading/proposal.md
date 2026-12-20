# Proposal

## Why

The ship is drawn as a flat white square with a cyan dot, the only remaining placeholder
in a world whose tiles are now pixel-art sprites. Giving it a retro rocket sprite that
faces its heading and fires thrusters while moving makes the player's position and motion
readable at a glance during turn execution.

## What Changes

- Draw the ship as a 16x16 pixel-art rocket sprite (light hull, cyan canopy, red stripe,
  dark outline) with a thruster flame that animates while the ship is thrusting, instead
  of a flat white square.
- The ship faces the direction it is heading: it starts facing East (toward the station),
  turns to face each move direction when a move executes, and faces the blocked tile on a
  bump. Scan and idle leave the heading unchanged.
- Thrusters are on during the move tween and the bump nudge, and off when idle (including
  scan, salvage follow-up and tick phases).
- No change to game rules, pathfinding, reachability, fog, resources, HUD layout or queue.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: adds a requirement for the ship sprite, its heading and its thruster
  state; the existing "Ship movement animation" requirement is unchanged (the ship still
  tweens between tiles).

## Impact

- `src/Main.elm`: new `heading` direction on `Model` (initial East), updated on move and
  bump events; `DrawView` gains `shipHeading` and `thrusting`.
- `src/port.js`: ship drawn with `drawMask` from a rotated rocket mask and a flame mask,
  replacing the two `fillRect` calls.
- `tests/GameTest.elm`: tests for initial heading, heading after move/bump, heading kept
  on scan, and `DrawView` heading/thrusting flags.
- No changes to `openspec/specs/` other than the `canvas-hud` delta.
