# Proposal

## Why

The tile action menu is unintuitive: it hides `Scan`, `Undo` and `Submit` behind an
explicit tap on the queue-end tile, duplicates controls that already live in the
cockpit, and is easy to miss. The cockpit itself exposes every action as a flat
row of text buttons (`N`, `E`, `S`, `W`, `Scan`, `Undo`, `Submit`), leaving no
place for future abilities and no keyboard play. An ability bar in the cockpit
replaces the popup menu and gives abilities a natural, targetable interaction.

## What Changes

- **Action bar replaces the HUD button row.** The cockpit shows four ability slots
  (`1`–`4`) with `Scan` in slot 1 and three empty reserved slots, plus a big red
  `Submit` button on the right of the same row. The `N`/`E`/`S`/`W`/`Scan` HUD
  buttons are removed (movement stays tile tapping); `Undo` stays as a small button
  beside the queue slots.
- **Tile action menu removed.** The popup menu beside the queue-end tile, its
  model state, its renderer layout, its pointer port and the tile-menu
  requirements are all removed.
- **Abilities are armed and targeted.** Activating a slot (click or key `1`–`4`)
  arms its ability. While an ability is armed, the movement budget drops by one
  (`N - 1` minus the queued actions), so the reachable highlight, reachable
  borders and pathfinding shrink accordingly, and the hovered tile previews the
  path plus the ability marker. Committing a reachable tile appends the path
  followed by the armed ability, then disarms (one-shot).
- **Scan executes where the ship lands.** `Scan` remains an ordinary queue action
  that runs at the ship's position when its queue slot executes, so a path plus
  `Scan` scans the destination tile's ring. Committed scans are marked on the tile
  where they run in the queue preview.
- **Keyboard shortcuts.** Keys `1`–`4` arm/toggle the matching ability slot and
  `Space` submits the turn while playing; `Space` also advances the starting
  dialogue. Keys are ignored on the title, help and result screens and while a
  turn is executing.
- **Dialogue, help and lockout text updated.** The how-to-play panel describes the
  ability bar, tile navigation and submit; the dialogue gate and execution lockout
  also cover ability shortcuts.

## Capabilities

### New Capabilities
- `ability-bar`: ability slots in the cockpit, arming and disarming a targeted
  ability, the reduced movement budget and preview markers while armed, committing
  path plus ability, and the `1`–`4` / `Space` keyboard shortcuts.

### Modified Capabilities
- `canvas-hud`: HUD bar draws the ability slots, the big red Submit button and
  Undo instead of the N/E/S/W/Scan buttons; pointer routing and hit-testing cover
  the new controls; the tile menu is no longer drawn or hit-tested.
- `tile-navigation`: the tile action menu requirements are removed; interactive
  mode, reachable radius, path preview and destination commit account for an
  armed ability and its reserved action slot; committed scans get a tile marker.
- `start-dialogue`: `Space` advances the dialogue; ability shortcuts and the
  ability bar are gated while the dialogue is active.
- `turn-queue`: execution lockout covers ability arming and keyboard shortcuts
  instead of opening the tile action menu.
- `game-flow`: the how-to-play panel text reflects tile navigation, the ability
  bar and the Submit control.

## Impact

- `src/Main.elm`: remove `menu`, `MenuView`, `MenuScan`, `MenuUndo`,
  `MenuAction`, `menuButtons`, `menuOptionView` and `menuMessage`; add armed
  ability state, ability slot and keyboard message handling, reduced budget in
  `reachableCells`, scan markers in the draw view, new HUD payload and help text.
- `src/port.js`: remove `menuLayout`, `menuColors`, `lastMenu` hit-testing and
  the menu draw pass; draw ability slots, the red Submit button and Undo; add the
  `keydown` listener and keyboard port.
- `tests/GameTest.elm`: replace tile-menu tests with ability-bar, budget,
  preview-marker and keyboard tests; update HUD payload and help-text assertions.
- `openspec/specs/`: synced main specs for the capabilities above on archive.
- No new dependencies.
