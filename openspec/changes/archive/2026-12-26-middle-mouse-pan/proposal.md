# Proposal

## Why

The world view is always centred on the ship unless the four-tile dead zone is crossed, so the player cannot look around the map to scout nearby tiles, the station, or the route ahead before committing a move. Middle-mouse drag is the standard map-pan gesture and the canvas currently ignores the middle button.

## What Changes

- Middle-mouse drag over the world area pans the camera 1:1 with the pointer (drag right moves the view right, i.e. the world follows the cursor). The drag moves the camera anchor and the rendered camera together, so tiles, overlays, ship and menu stay aligned with the pointer.
- While a pan is in progress the ship-follow re-centring is suspended; the view stays where the player left it until the ship next moves. When the ship moves, follow re-engages and the existing spring eases the camera back to the ship (or keeps the panned view if the ship is still inside the dead zone).
- Middle-button input does not hover or tap tiles, HUD controls, menu options or screen buttons, and never opens the tile menu or commits a path. Browser middle-click autoscroll is suppressed on the canvas.
- Panning is available whenever the world is drawn (playing, station, result, dialogue, during turn execution); it is disabled on the title and help screens.
- Hover is cleared when a pan starts and is not updated while dragging.
- Touch panning, mouse wheel and zoom are out of scope.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: new requirement for middle-mouse drag panning; the camera dead-zone / smooth re-centring requirement is amended so follow is suspended while the player has panned and resumes on the next ship move; canvas pointer routing treats the middle button as pan input only.
- `tile-navigation`: pointer input requirement amended so middle-button drag never sets the hovered target, never commits a path and never opens the tile menu.

## Impact

- `src/Main.elm`: `Model` gains pan-drag state and a follow-suspended flag; new messages/ports for pan start, move and end; `recenter` is skipped while follow is suspended and re-enabled when the ship moves; `hovered` cleared on pan start; camera state still resets on `startRun`.
- `src/port.js`: `pointerdown` / `pointermove` / `pointerup` / `pointercancel` / `lostpointercapture` handling for the middle button, pointer capture, `preventDefault` on middle `mousedown` to suppress autoscroll, hover suppression while dragging.
- `tests/GameTest.elm`: tests for pan updating the camera anchor/position, follow suspension and re-engagement on the next ship move, no re-centre during a pan, hover cleared, pan gating by screen, and pan input ignored for tile/hud/menu routing.
- `openspec/specs/canvas-hud/spec.md` and `openspec/specs/tile-navigation/spec.md`: synced on archive.
- Land before the in-flight `pure-elm-webgl-render` change, which moves pointer handling from `port.js` into Elm.
