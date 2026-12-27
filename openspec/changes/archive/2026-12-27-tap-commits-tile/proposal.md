# Proposal

## Why

Tile selection currently has two separate behaviours that disagree. On a mouse,
the `pointermove` before a click sets the hovered tile so the click commits on
the first press; on a touch device (or after the tutorial, where routing falls
back to the generic tile path) a tap only sets the hovered tile and a second tap
on the same tile is required to commit. The tutorial works around this with its
own first-tap commit path, so tapping a tile commits during the tutorial but
not outside it. Tapping should always commit the tile it lands on, and mouse
hover should remain purely a preview.

## What Changes

- **BREAKING** Remove the two-tap touch sequence: a tap (touch or mouse click)
  on a reachable tile SHALL commit it on the first tap, without requiring a
  prior hover or a second tap on the same tile. A tap SHALL NOT set or move the
  hovered tile and SHALL NOT show a hover-only preview.
- Mouse hover keeps its preview: moving the pointer over a world tile still
  sets the hovered target and shows the dim path / target / ability-marker
  preview until the pointer leaves or a pan starts. Hover is the only thing
  that drives that preview.
- Unify the tile-commit path: the tutorial's dedicated first-tap commit helper
  and its duplicate tile routes are removed; one commit operation serves both
  tutorial and normal play, and the tutorial keeps only its input gating
  (rejecting taps on tiles other than the guided one).
- A tap on an unreachable tile, or on a tile with nothing to commit, changes
  nothing (no hover is set, no marker is stored).
- Tapping the ship's tile still commits an armed ability in place when the
  queue is empty, and otherwise queues the path back to the ship; with nothing
  armed and an empty queue it does nothing.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `tile-navigation`: remove the "Pointer input on mouse and touch" requirement
  and add "Tile tap commits the tapped tile" (single tap commits on every
  device; hover is mouse-only preview); modify "Path preview" so it is driven
  by a hovered tile only (a tap commits instead of previewing) and
  "Interactive movement mode is always on" so tapping the ship with an empty
  queue and nothing armed no longer clears a hover, because taps no longer set
  one.
- `tutorial`: the "Tutorial allows only the next action" requirement — the
  first-tap commit and the two-tap exception wording go away; every tile tap
  commits the tapped tile and the tutorial simply ignores taps on tiles other
  than the guided one, while mouse hover still previews.
- `canvas-hud`: the "Two-finger touch input is pan only" requirement — the
  single-finger scenario describes the unified tap-commits behaviour instead of
  the two-tap preview/commit.

## Impact

- `src/Main.elm`: `tapTile` gains one unified tile-commit path; the tutorial
  helpers `tutorialTileTarget`, `commitTutorialTile`, `queueTutorialPath` are
  removed; the hovered-preview state remains fed only by `HoverTile`.
- `src/port.js`: no routing change expected (mouse `pointermove` still sends
  `tileHover`; `click` sends `tileTap`); no layout or drawing changes.
- `tests/GameTest.elm`: navigation, tutorial, ability and execution tests that
  double-tap or pre-hover a tile before committing are updated for single-tap
  commits; new tests for first-tap commit outside the tutorial and for a tap
  not setting a hover preview.
- No save format, settings, HUD layout, mining or pickup-log changes.
