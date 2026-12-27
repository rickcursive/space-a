# Proposal

## Why

On small screens the world view shows only a few tiles around the camera, so
the space station is often just off-screen with no clue which way to fly. An
always-on edge arrow pointing at the station gives the player a constant
direction cue without opening the map or using a Ping action.

## What Changes

- While the world is drawn, when the station footprint is visible (at least
  one of its four tiles is known) but no footprint tile lies inside the
  shown grid, the canvas SHALL draw a permanent yellow arrow on the edge of
  the world area pointing toward the station.
- The arrow sits on the side of the world edge the station lies toward
  (`left`, `right`, `top` or `bottom`), positioned along that edge nearest
  the station's direction and clamped inside the world area above the HUD
  bar.
- The arrow is static (no blink, no animation), display only (no hit area,
  no pointer handling) and changes no GAME rules, HUD layout, minimap or
  saves.
- The arrow is hidden when the station is inside the view, when the station
  is not yet known under fog of war, and while the full map overlay is open;
  it is not drawn on the title and help screens, which draw no world.
- The arrow SHALL disappear in the same frame any tile of the station
  footprint enters the shown grid (including partial entry at an edge, and
  when a camera pan, station glide or window resize brings the station into
  view), and reappear once the station is off-screen again.
- `canvas-hud` spec: new requirement "Station edge arrow when off-screen".

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: new "Station edge arrow when off-screen" requirement — when
  the arrow appears (station known, off the shown grid, world drawn, map
  closed), which edge it is placed on, its yellow pixel look, and that it is
  static and display only.

## Impact

- `src/Main.elm`: derive the arrow payload (`side`, `x`, `y` in logical px)
  from the station visual anchor, camera, grid size and fog knowledge, and
  add it to the frame view; no state machine or save changes.
- `src/port.js`: draw the arrow on the canvas from the new payload.
- `tests/GameTest.elm`: tests for the arrow payload (shown off-screen with
  the right side, hidden when in view, unknown or on title/help/map, and
  clamped on the edge).
- No layout, HUD, minimap, save format or game-rule changes.
