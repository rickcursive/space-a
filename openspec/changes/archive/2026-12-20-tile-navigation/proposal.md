# Proposal

## Why

Movement can only be queued through the HUD action buttons, one cardinal step at a time, and the player has no visual feedback on where queued actions will take the ship. Pointing at a destination tile on the canvas is a more direct way to plan a turn.

## What Changes

- Tapping the ship tile toggles an interactive navigation mode on and off.
- In interactive mode, tiles within reach of the remaining action slots are highlighted (reachable radius) and hovering or tapping a reachable tile previews the path the ship would take: the path already committed by the queue, plus the extra path to the target.
- Selecting a reachable tile appends the shortest path (cardinal moves, routed around known debris) to the end of the action queue, subject to the existing action limit N. Unseen tiles are treated as passable.
- Pointer input on the canvas is handled through new Elm ports; the queue stays the single source of truth and the HUD (queue text, Undo, Submit) keeps working unchanged.
- Desktop: hover previews, click commits. Touch: first tap previews, second tap on the same tile commits.
- Submitting a turn exits interactive mode.

## Capabilities

### New Capabilities
- `tile-navigation`: interactive pointer-driven tile navigation — mode toggle by tapping the ship, reachable-radius highlight, path preview, and destination selection translated into queued move actions.

### Modified Capabilities
<!-- None: the queue still accepts at most N actions in order; click-appended moves use the same queue and limits. -->

## Impact

- `src/Main.elm`: new incoming ports (hover/click tile), `Model` fields for interactive mode and hovered tile, pure reachable/path selection, `DrawView` extensions for reachable tiles, queue path, hover path, and target marker.
- `src/port.js`: canvas pointer events (move/click/touch) mapped to tile coordinates, and rendering of the new preview data.
- `index.html`: pointer-event handling relative to the canvas (canvas is below the `#app` overlay).
- `tests/GameTest.elm`: tests for reachable radius, path selection around known debris, appending within the limit, and mode toggle.
