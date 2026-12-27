# Proposal

## Why

During the tutorial, tapping a tile on a touch device (or a trackpad tap whose
pointerdown reports a non-mouse type) only sets the hovered tile: the blue
path-arrow preview appears, but the tutorial step never advances and the
tutorial dialogue never opens. On a mouse the hover comes from `pointermove`
before the click, so the same tap commits; on touch no `pointermove` runs for
the tap, and the tap still enters the normal two-tap tile-selection path
instead of being handled as the tutorial's single guided tap.

## What Changes

- On a tutorial step that asks for a single tile action (path step, laser
  target step, scan target step, salvage path and salvage target steps), a tap
  on the accepted tile SHALL perform that action on the first tap, without
  requiring a prior hover or a second tap on the same tile.
- A tap on any other tile during those tutorial steps SHALL be ignored: it
  SHALL NOT set or move the hovered target, SHALL NOT show a path preview or
  target marker, and SHALL NOT change the queue, ship, armed ability or
  tutorial step. The guided highlight and the tutorial's own blinking border
  stay the only overlay.
- Outside the tutorial, touch tile selection keeps its existing two-tap
  behaviour (first tap previews, second tap commits).
- Presentation on the canvas follows the same rule: tile taps during a
  tutorial step are routed straight to the game and never rendered as a
  hover preview.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `tutorial`: items 1 and 2 of "Tutorial allows only the next action" and the
  "Other actions are ignored" scenario — a tap on the highlighted tile acts as
  the step's action on the first tap even when no hover preceded it, and taps
  on other tiles are ignored without moving the hover/preview.
- `tile-navigation`: the "Pointer input on mouse and touch" requirement —
  during a tutorial step the two-tap touch preview/commit sequence does not
  apply; the guided tile is committed by one tap and other tiles are ignored.

## Impact

- `src/Main.elm`: tutorial input gating and tile-tap handling (`tapTile`,
  `tutorialAllows`, the tutorial target helpers), tutorial frame view
  (`interactive` / hover path / target marker passed to the canvas).
- `src/port.js`: only if the canvas hover/click routing needs to drop the
  touch hover for tutorial taps; no layout or drawing changes.
- `tests/GameTest.elm`: tutorial tests that currently pre-hover before a tap,
  plus new tests for first-tap commit and ignored off-target taps.
- No save format, settings, station, HUD layout or mining changes.
