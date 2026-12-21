# Proposal

## Why

The camera feels too snappy. When the ship crosses the two-tile dead zone, the
camera pans the full three tiles to the ship in a fixed 120 ms smoothstep
tween — faster than the ship's own 150 ms one-tile move — so it whips across
the screen and stops dead. The dead zone is also small enough that almost every
few moves retriggers it, and the pan anchors on the previous pan's target
rather than the rendered position, so any longer pan would jump.

## What Changes

- Replace the discrete 120 ms camera pan with a continuous, critically damped
  spring follow toward the camera anchor: the camera starts from rest, glides
  to the anchor and settles softly (no fixed duration, no snap).
- Keep the tile anchor and the dead zone as hysteresis, but widen the margin
  from 2 to 4 tiles (still clamped to at most half the visible grid in each
  axis).
- Check the dead zone every frame against the ship's tweened position instead
  of only when a move applies, so the anchor updates as the ship crosses the
  margin rather than after the move lands.
- Camera rendering, coordinate mapping and hit-testing keep using the
  fractional camera position as before; `port.js` is unchanged.
- Frame keep-alive (idle-frame check and the draw payload's `animating` flag)
  follows the camera until the spring settles instead of until `pan` ends.

## Capabilities

### New Capabilities
- (none)

### Modified Capabilities
- `canvas-hud`: the camera dead-zone requirement changes from a two-tile
  margin with a short re-centring pan to a four-tile margin with a continuous
  spring follow that settles to centred; the frame clock requirement advances
  the camera follow instead of camera pans.

## Impact

- `src/Main.elm`: `Model` camera state (`camera` anchor stays; `pan` replaced
  by fractional camera position and velocity), `recenter` runs per frame,
  `stepFrame` integrates the spring, `cameraFloat`, `isIdleFrame` and
  `drawView.animating`, `deadZoneMargin` default 4, `Pan`/`panDuration`
  removed.
- `tests/GameTest.elm`: camera tests and the execution-running helpers updated
  to the settled-camera condition; new tests for the 4-tile margin, per-frame
  anchor check, smooth non-snapping follow and settling.
- `openspec/specs/canvas-hud/spec.md`: synced on archive.
- `src/port.js`: no change.
