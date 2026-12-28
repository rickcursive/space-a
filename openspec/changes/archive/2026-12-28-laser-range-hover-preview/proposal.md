# Proposal

## Why

The hover path preview is a plain shortest-path lookup over reachable tiles and
ignores both the mining laser range and what a click actually commits. Hovering
a known mineable tile shows no path even when clicking it would queue moves to
a firing tile, while hovering some tiles (for example any non-mineable tile
while Laser is armed) shows path arrows that a click does not commit. The
hover preview should show exactly the moves that clicking the tile locks in.

## What Changes

- The hover path preview is derived from the same commit decision a click uses:
  - Hovering a known mineable tile with no ability armed (or with Laser armed)
    previews the shortest move path to the firing tile that committing `Laser`
    would choose within laser range and the remaining action slots. When no
    firing tile is reachable within range and slots, no path arrows are shown.
  - With Laser armed, hovering a non-mineable tile shows no path arrows, since
    clicking it appends nothing.
  - Hovering any other reachable tile keeps the shortest path preview within
    the remaining budget; an ability marker rule stays as is.
  - A known mineable tile opened for routing by a queued `Laser` previews the
    moves the next mining click would actually append, not a walk onto it.
- No change to the target marker, the committed queue arrows, marks, or any
  game state.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `tile-navigation`: the path preview requirement defines the hover path as the
  moves a click on the hovered tile would commit, including the laser-range
  aware firing path for mineable tiles and no path when a click would append
  nothing.
- `ability-bar`: the armed and queued ability markers requirement limits the
  Laser-armed hover preview (marker and path arrows) to a committable known
  mineable tile and shows none for any other hovered tile.

## Impact

- `src/Main.elm`: the `hoveredPath` computation in `drawView` (around the
  `parents` / `hoveredPath` let bindings) mirrors the click commit rules
  (`laserCommit`, `pathActions` / `pathCoords`); no change to `tapTile`
  semantics or `src/port.js`.
- `tests/GameTest.elm`: hover preview tests for an in-range mineable tile, an
  out-of-range mineable tile, a non-mineable tile with Laser armed, and a
  mineable tile opened by a queued `Laser`.
- Main specs synced on archive: `tile-navigation`, `ability-bar`.
