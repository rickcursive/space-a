# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `Model.camera : Coord` is the integer tile at the world-area centre and the target of a critically damped spring (`camPos`, `camVel`, `ω = 14`). `recenter` runs every frame from `stepFrame` (`src/Main.elm:3405-3421`): when the ship's animated position leaves a four-tile dead zone around `camera`, it sets `camera = model.ship`.
- `cameraFloat` returns `camPos`; `viewportToWorld` / `worldToViewport` / `tileString` / overlays / menu anchor all map through it. `port.js` renders the fractional camera as `camFracX/Y = cam - round cam`, so sub-tile offsets already work with no renderer change.
- `port.js` handles pointer input on the canvas: `pointermove` (mouse only) sends `tileHover`, `click` sends `shipTap`, `dialogueTap`, `screenAction`, `hudAction` or `tileTap`. `click` fires only for the primary button; the middle button fires `auxclick` and browser autoscroll on `mousedown`. There is no `pointerdown` handler, pointer capture or button check today.
- Pointer routing currently keys off `lastScreen` (title/help/result/station), `lastHud`, `lastMenu` and `lastFrame.dialogue`. Title/help are the only screens that draw no world.

## Goals / Non-Goals

**Goals:**
- Middle-drag pans the camera 1:1 with the pointer in logical pixels, with no spring lag while dragging.
- The pan changes the camera anchor, so overlays, ship, menu and hit-testing follow with no extra offset state.
- Ship-follow is suspended while a pan holds the view and resumes on the next ship move.
- No new browser dependency, no renderer change beyond input handlers.

**Non-Goals:**
- Touch panning, wheel zoom, keyboard pan or a recentre button.
- Pan inertia, momentum or spring easing under the drag.
- Changing camera follow margins, spring parameters or the world renderer.
- Supporting the middle button on non-mouse pointers (pen/touch).

## Decisions

### Pan state lives in Elm, input decoded in `port.js`

Add to `Model`:

```
pan : Maybe { x : Float, y : Float }   -- last pointer position (logical px) while dragging
followSuspended : Bool                 -- ship-follow paused by a player pan
```

Ports: `panStart : () -> Cmd msg` is not needed; use incoming ports `panStart : () -> Sub msg`, `panMove : (Point -> msg) -> Sub msg`, `panEnd : () -> Sub msg` (or a single `pan : ({ phase, x, y } -> msg) -> Sub msg`). `port.js` sends the pointer position in logical canvas px, the same mapping `pointerLogical` already produces for hover/tap.

- `PanStart`: `pan = Just pos`, `followSuspended = True`, `hovered = Nothing`, `camVel = { 0, 0 }`.
- `PanMove`: `dx = pos.x - old.x`, `dy = pos.y - old.y`; `camPos -= (dx / tileSize, dy / tileSize)` so the map follows the cursor (drag right moves the camera west); `camera = { x = round camPos.x, y = round camPos.y }`; `pan = Just pos`. No spring step while `pan /= Nothing`.
- `PanEnd`: `pan = Nothing`; `camPos` is already at `camera` (integer), so `cameraSettled` is true and no frames are requested.
- In `stepFrame`: `recenter` is a no-op when `followSuspended` is true (or while `pan /= Nothing`).
- In the move-applied path (after a move action lands, or when `model.ship` changes): set `followSuspended = False`. `recenter` then compares the ship against the panned `camera` anchor: outside the four-tile dead zone it sets `camera = model.ship`, and the existing spring eases `camPos` there; inside the dead zone the camera stays where the player panned it.
- `startRun` / `init` reset `pan = Nothing`, `followSuspended = False`.

### Why suspend follow instead of keeping a separate pan offset

Alternative: `panOffset : {x, y}` added to the camera for rendering and hit-testing while `camera` stays ship-anchored. Rejected: `cameraFloat`, `viewportToWorld`, `tileString`, overlays and menu anchor would all need the offset threaded through, and re-enabling follow would snap the view back and lose the offset. Moving the anchor reuses every existing camera mapping; the spring return is free.

Alternative: a persistent "manual camera" mode until an explicit recentre. Rejected: one more mode to learn and a dead end if the player forgets; resuming on the next ship move is automatic and predictable.

### Pointer handling in `port.js`

- `mousedown` with `button === 1` calls `preventDefault()` to suppress autoscroll (some browsers ignore `pointerdown` prevention for this).
- `pointerdown` with `button === 1` and `pointerType === "mouse"`: ignore on `title`/`help` (track the last drawn screen kind); otherwise `setPointerCapture(e.pointerId)`, `preventDefault()`, send `panStart` with the logical pointer position. No `tileTap`/`tileHover` is sent.
- `pointermove` while panning: send `panMove` with the logical position; do not send `tileHover`. `pointermove` otherwise behaves as today.
- `pointerup` / `pointercancel` / `lostpointercapture` while panning: send `panEnd` and clear the panning flag. `pointerleave` does not end a captured pan.
- `click` and `auxclick`: the middle button's `click` does not fire, and `auxclick` is ignored; existing click routing is unchanged.
- The `PanStart` gate uses the screen kind last drawn, not Elm state: panning is allowed on playing, station, result and dialogue, not on title/help.

### Tests

Elm tests drive the new messages directly with synthetic pointer positions and viewport sizes; `tileSize` is the existing 16 px constant. Cover: drag right by 32 px moves `camera` and `camPos` two tiles west; a pan away is not undone by `stepFrame` frames; a later move re-enables follow and the spring reaches the ship; a short pan with the ship inside the dead zone keeps the panned camera; hover is cleared on `PanStart`; pan messages are ignored on title/help; pan does not change queue, ship, turn or resources.

## Risks / Trade-offs

- [Integer camera anchor rounds while dragging] → `camPos` is fractional and `camFracX/Y` renders the sub-tile offset, so the drag is smooth; `camera = round camPos` keeps hit-testing and `tileString` aligned with what is drawn.
- [Pointer leaves the canvas mid-drag] → pointer capture keeps `pointermove`/`pointerup` flowing to the canvas until release.
- [Middle button does not fire `click` in all browsers] → handled by `pointerdown`/`auxclick` explicitly; no reliance on `click` for button 1.
- [Autoscroll on some browsers] → `preventDefault` on both `mousedown` and `pointerdown`.
- [In-flight `pure-elm-webgl-render` moves pointer handling to Elm] → this change lands first; the port messages and Elm state carry over, only the DOM event wiring moves later.
- [Camera follow tests assume recentre runs every frame] → tests that set `camera` directly are unaffected; new tests set `followSuspended` where needed.
