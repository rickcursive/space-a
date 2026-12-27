# Design

## Context

Queue edits happen through `addAction` / `removeAction` in `src/Main.elm`, and
tile taps through `tapTile`. Committed ability markers are plain data on the
frame (`marks`: tile plus `scan` / `ping` / `laser`), drawn by `src/port.js`
as 9 px 1-pixel icons at their tile; the HUD queue slots and ability slots (1
Scan, 2 Ping, 3 Laser) reuse the same three icon masks. The pickup log already
demonstrates the animation pattern: entries carry `age`, `stepFrame` advances
them, the frame view interpolates camera-relative screen positions, and the
RAF loop keeps running only while `animating` is set and the idle-frame check
lets the frame through.

## Goals / Non-Goals

**Goals:**
- One pop-and-shrink cue per ability entering the queue, on its committed
  tile.
- Queue-end tap cycle as a small local edit of the queue in `tapTile`.
- Keep the RAF loop and idle-frame shortcut correct while icons are in flight.

**Non-Goals:**
- No animation for plain move actions.
- No change to armed preview markers, resolution cues or the HUD layout.
- No new save state; in-flight icons are transient.

## Decisions

- **Flight state lives in `Model`, geometry in the frame view.** A short list
  of entries (kind, target tile, age) is added to the model and aged in
  `stepFrame` like `model.log`, dropped at 250 ms. `FrameView` exposes them
  with camera-relative tile-centre screen positions and a 0..1 progress, the
  same way `logFlights` does. This keeps pixel coordinates out of Elm state and
  keeps tests able to assert on the frame.
- **Start point and end point are the target tile.** The icon is drawn
  centred on the tile where its marker stays, with the cell size shrinking from
  `floor(3 * tileSize / 9)` logical px per icon pixel (three tiles across) down
  to 1 (the 9 px tile icon), so it pops up and collapses in place. Alternative:
  fly in from the HUD ability slot or the world-area centre (earlier drafts);
  rejected as too prominent — the user preferred an in-place shrink.
- **Flights are emitted in `addAction`.** Any call that appends an action to
  the queue (`addAction` / `queueAction`, the cycle's `addAction Scan` / `addAction Ping`,
  armed commits) adds the flight entry for an ability action, so no caller can
  queue an ability without the cue. Undo and cycling back to moves only drop
  any flight whose kind/target no longer has a queued action so a stale flight
  never lingers.
- **Cycle as a queue-tail rewrite in `tapTile`.** When nothing is armed, the
  tap resolves to a zero-length path (the tap lands on `queueOrigin`) and the
  queue is non-empty, inspect the last action: `Scan` -> replace with `Ping`;
  `Ping` -> drop it; anything else -> append `Scan` if a slot is free. Placed
  before the generic path commit so the tap is consumed there. Alternatives:
  a separate tap-region detection or comparing the tap coordinate to the
  previewed path end; the zero-length path already identifies that tile.
- **Idle-frame check must include flights.** `animating` and `isIdleFrame`
  must treat a non-empty flight list as animating, otherwise `stepFrame` is
  suppressed mid-flight and icons freeze at their first frame.

## Risks / Trade-offs

- Icon starts three tiles across on the target tile → reads as a cue without
  covering the screen; may overlap neighbouring tiles for part of the shrink.
- Animation dropped while the icon already visually ended → acceptable; the
  committed marker takes over at the same tile.
- Cycle in a full queue cannot add Scan → the tap is a no-op as specified.
- `tapTile` gains one more branch; kept small and covered by GameTest tests.
