# Proposal

## Why

Playtesting feedback: the committed path highlight is easily confused with debris (both read as a grey filled square), and debris itself does not read as a solid obstacle. The fix is to give debris a rocky silhouette and to draw path previews as directional arrows over a faint tint instead of a flat fill.

## What Changes

- Debris tiles are drawn as a jagged rock cluster (notched silhouette, dark base, 3 tones + outline) with 2-3 variants chosen by a hash of the world coordinate, so a debris field does not look copy-pasted and reads as an obstacle rather than a highlight.
- Path preview overlays (committed queue path and hover path) keep a faint tile tint but add a direction arrow glyph per step: solid/bright for committed moves, dim for the hovered extension.
- `DrawView` carries direction per path step (`{ col, row, dir }`) instead of bare positions, derived from consecutive positions in `queuePositions` / `hoveredPath`.
- In interactive mode, queueing the last remaining action (committed path or menu `Scan`) auto-submits the turn instead of opening the tile action menu; HUD queuing is unchanged.
- Out of scope: an icon language for other tile kinds (fuel, oxygen, station); numbering the committed arrows; any change to pathfinding, reachability, or turn rules.

## Capabilities

### New Capabilities

### Modified Capabilities
- `canvas-hud`: tile rendering gives debris a rocky silhouette; interactive path overlays are drawn as arrows over a faint tint.
- `tile-navigation`: the path preview is rendered as directional arrows distinguishing committed moves from the hovered extension; interactive mode auto-submits when the queue reaches the action limit.

## Impact

- `src/port.js`: debris tile drawing and path overlay drawing.
- `src/Main.elm`: `DrawView` path fields gain direction (or an arrow step view); `TileView` gains a rock `variant` computed from the world coordinate.
- `tests/GameTest.elm`: the path preview tests (`path preview fills tiles without an outline`, `hovering a reachable tile previews the extra path`, `queue preview does not stop at unseen debris`) adapt to the new view shape.
