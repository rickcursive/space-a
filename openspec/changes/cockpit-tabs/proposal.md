# Proposal

## Why

Build mode is currently a mode switch drawn as an ordinary action button (`BUILD`) in the cockpit queue row, next to `UNDO`, with a matching `EXIT` button in the builder HUD and a `B` key toggle. Nothing about a button in the queue row says "this replaces the whole cockpit": entering build rebinds the digit keys `1`-`4`, hides the queue row and changes what `SUBMIT` means, and the `BUILD` button is greyed out whenever the queue is non-empty, a turn is executing or the tutorial is running. The switch between the two cockpit views should be an obvious, quiet, part of the HUD chrome itself.

## What Changes

- The cockpit HUD becomes a tabbed container. Two icon-only tabs (a red spaceship and a wrench) sit on the HUD's top edge, left-aligned with the HUD content block, straddling the border between the world and the HUD bar. The active tab attaches to the bar; the inactive tab is dimmed and sits slightly lower.
- The **spaceship tab** shows the ship view (ability slots, queue, Undo); the **wrench tab** shows the build view (part catalogue, placed counter). The shared top row (fuel, oxygen, scrap, turn) and the Submit button stay in both views, and Submit keeps ending the turn while staying in the current view.
- **BREAKING (UI)**: the `BUILD` button, the `EXIT` button and the `B` keyboard shortcut are removed. The wrench tab enters build mode when `canBuild` holds and is dimmed and inert otherwise; the spaceship tab is the only way back to the ship view. The how-to-play panel text no longer mentions `B` and explains the tabs instead.
- During the tutorial the tab strip appears only when the cockpit is fully revealed, and the wrench tab stays dimmed and inert until the tutorial ends.

## Capabilities

### New Capabilities
(none)

### Modified Capabilities
- `freighter-build`: build mode entry and exit move from the `BUILD`/`EXIT` controls and `B` key to the two cockpit tabs; the builder HUD keeps the catalogue, placed counter and Submit but no longer carries an `EXIT` control.
- `canvas-hud`: the bottom cockpit HUD draws the two-tab strip on its top edge and swaps the body between ship view and build view; the `BUILD` control is gone; pointer routing sends tab clicks to the view switch even though the tabs overhang the world area.
- `tutorial`: the tab strip joins the staged cockpit reveal and stays dimmed and inert while the tutorial runs.
- `game-flow`: the how-to-play panel explains switching cockpit views with the HUD tabs instead of the `B` key.
- `state-persistence`: wording of the build-mode save requirement updated to the tabbed views (behaviour unchanged: a restored run resumes in the ship view).

## Impact

- `src/Main.elm`: `hudView` / `CockpitView` (tab strip visibility and active view), `hudMessage` (drop `"Build"` / `"Exit"`, add tab activation), `toggleBuildMode` / `exitBuildMode`, `KeyAction "build"` removal, how-to-play lines, `hudLayout` inputs.
- `src/port.js`: `hudLayout` tab strip geometry and hit-testing above `barY`, tab drawing (rocket and wrench masks), removal of the `BUILD` / `EXIT` buttons and `KeyB` listener, pointer routing order (tabs before tile taps).
- `tests/GameTest.elm`: build mode entry/exit tests, `hudMessage` tests, tutorial reveal tests, HUD payload tests.
