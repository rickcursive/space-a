# Proposal

## Why

Queueing an ability or a move gives weak feedback: when Scan, Ping or Laser is
committed, its marker simply appears on its tile, and a tile tap that lands on
the tile the queue already ends at does nothing at all. Players cannot tell at
a glance whether their tap was accepted, and on the last movement tile of the
queue there is no quick way to add or change a Scan or Ping.

## What Changes

- **Queued ability icon cue**: whenever a Scan, Ping or Laser action enters
  the queue (armed commit on a tile, armed commit in place, or the queue-end
  tap cycle), its icon pops up on the tile where the marker will stay, starting
  three tiles across and shrinking in place to the 9 px tile icon over roughly
  250 ms. When the action leaves the queue (Undo or cycling back to moves only)
  the animation is dropped, and it ends as the ordinary committed marker.
- **Queue-end tap cycle**: with a non-empty queue and no ability armed, tapping
  the tile where the queue currently ends toggles its trailing ability action:
  moves only -> Scan -> Ping -> moves only. Adding Scan or Ping requires a free
  action slot; cycling back to moves only frees the slot. The cycle edits the
  trailing ability of the queue like any other queue action (Undo, Submit,
  execution and markers behave as before).
- Taps on the ship tile with an empty queue, armed-ability taps, taps on any
  other reachable tile, and taps while executing keep their current behaviour.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `tile-navigation`: add "Tapping the queue-end tile cycles Scan, Ping and
  moves only" (non-empty queue, nothing armed, free-slot rule, moves-only
  first and last, no effect elsewhere), keeping "Tile tap commits the tapped
  tile" and the empty-queue ship-tap rule intact.
- `ability-bar`: add "Queued ability icon flight" (Scan, Ping and Laser pop
  up on their committed tile three tiles across and shrink in place to tile
  size, dropped when the action leaves the queue or Undo is pressed).

## Impact

- `src/Main.elm`: new model field for in-flight queued ability icons aged per
  frame like pickup-log entries; frame view exposes them with camera-relative
  screen positions; `animating` / idle-frame check keep the RAF loop running
  while an icon is in flight; `tapTile` gains the queue-end cycle branch and
  emits a flight when an ability enters the queue.
- `src/port.js`: draw the icons centred on the target tile with a shrinking
  cell size (three tiles across down to tile-icon size); no layout change.
- `tests/GameTest.elm`: tests for the queue-end tap cycle (free slot needed,
  cycle order, empty queue and armed tap untouched) and for icon flights being
  emitted, aged out and reported in the frame.
- No save format, settings, HUD layout, mining or pickup-log changes.
