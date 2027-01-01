# Proposal

## Why

Levels built in the editor can only place terrain and a station: there is no other ship anywhere in the game, so an authored level has nothing to fight, block or route around. The enemy ship is the first hostile object and the base the later enemy behaviour change builds on.

## What Changes

- A new **enemy ship** tile kind: a static hostile ship placed in a level, drawn with the player ship sprite in inverted colours, rotated to its heading by the editor rotation.
- The level editor palette gains an `enemy` control (after `grid`, so existing digit keys are unchanged). Painting with the armed enemy kind places an enemy on the cell with the editor rotation; the hover preview shows it rotated; the palette control previews it rotated. Repainting the cell with another kind replaces the enemy.
- The manual-level tile alphabet gains code `3` with the rotation letter (`3a`-`3d`), so an enemy round-trips through the editor export and the level grid and is drawn in manual-level play.
- Run rules for an enemy tile are the tile rules that already exist: it blocks movement and path finding, it is hidden by fog of war until known like any other tile, a queued laser will not target it and it never mines out. No enemy movement, no health, no attack, no collision damage.

Out of scope (deliberately deferred):

- No AI, movement, turn ticks, health, laser damage or collision damage; the ship cannot shoot or be shot by an enemy.
- No enemy in seeded runs or the starting ring; enemies exist only where a manual level places them.
- No per-enemy rotation in seeded content, no new save fields.

## Capabilities

### New Capabilities
- `enemy-ship`: the enemy ship tile in a manual level: its sprite, its 2-character tile code, and the run rules that apply to a tile of that kind.

### Modified Capabilities
- `level-editor`: the "Editor HUD palette of known tile kinds" requirement gains the enemy control, the "Editor palette rotates placeable tiles" requirement lists the enemy among the rotatable kinds, and the "Manual level format and list" requirement's 2-character code alphabet gains `3a`-`3d` enemy with rotation.

## Impact

- `src/Main.elm`: `Tile` gains `Enemy`; `EditorKind` gains `EditEnemy`; `editorKinds` appends `( EditEnemy, "enemy" )`; `paintEditor` gains the enemy branch; `tileCode` maps `Enemy` to `"3"`; `manualCodeTile` maps `"3"` to `Enemy`; `rotatable` returns `True` for `Enemy`; `blocksMovement` returns `True` for `Enemy`.
- `src/port.js`: an inverted `enemyShipColors` table next to `shipColors`; `drawEditor` palette icon draws the enemy with it; `drawEditorPreview` shows the enemy hover preview; `renderTileLayer`'s `code === "3"` branch draws the enemy at the cell's rotation letter with the inverted colours.
- `tests/GameTest.elm`: tests that the enemy is in the palette after the grid kind, that painting places an enemy with the editor rotation, that the exported code is `3a`-`3d`, that an enemy tile blocks movement and is drawn from a manual level, and that an enemy is not a laser target.
- `openspec/specs/level-editor`: synced after archive; `openspec/specs/enemy-ship` is new.
- Cross-change note: the in-flight `level-files` change (`.worktrees/level-files`, proposed) adds a JSON `IMPORT` decoder that parses the same 2-character codes back into editor state. Whichever of the two lands second must add code `3` to that decoder so an exported level containing an enemy imports again.
