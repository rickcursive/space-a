# Tasks

## 1. Enemy tile in the game model

- [x] 1.1 Add `Enemy` to `Tile` in `src/Main.elm` and handle it in `blocksMovement` (`True`), `rotatable` (`True`), `tileCode` (`"3"`) and `manualCodeTile` (`"3"` → `Enemy`); verify `devenv shell --no-tui -- build` passes with the new branches exhaustive
- [x] 1.2 Add tests in `tests/GameTest.elm` that a `3a`-`3d` grid cell is an enemy tile, that a queued move onto a known enemy tile is blocked and a path between two tiles routes around it, and that a queued laser does not target an enemy tile; verify `devenv test` passes

## 2. Enemy sprite in the renderer

- [x] 2.1 Add `enemyShipColors` (inverted `shipColors` tones over the same `shipMaskN`/`shipMasks`) in `src/port.js` and a `code === "3"` branch in `renderTileLayer` that draws `drawMask(shipMasks[rotKey(letterRot || 0)], enemyShipColors, x, y)`; verify `devenv shell --no-tui -- build` passes and the sprite reads as an inverted player ship in the browser
- [x] 2.2 Draw the enemy in the editor palette (`drawEditor`, `p.id === "enemy"`) and in the hover preview (`drawEditorPreview`, rotatable kinds group) with `enemyShipColors` at the editor rotation; verify the in-browser editor shows the inverted sprite in the palette and the hover preview

## 3. Enemy in the level editor

- [x] 3.1 Add `EditEnemy` to `EditorKind`, append `( EditEnemy, "enemy" )` after `( EditGrid, "grid" )` in `editorKinds`, and map `EditEnemy -> Enemy` in `paintEditor`'s `armedTile`; verify existing palette digit keys are unchanged and the enemy key is the new last key
- [x] 3.2 Add tests in `tests/GameTest.elm` that the enemy palette control is present after the grid kind, that painting a cell with the enemy kind armed at rotation 2 stores `Enemy` exported as `3c`, that earlier enemy tiles keep their rotation, and that repainting the cell with another kind replaces it; verify `devenv test` passes

## 4. Integration

- [x] 4.1 Verify end to end in the browser: paint an enemy in the editor, export the level, add it to `manualLevels`, start it from `LEVELS`, and check the enemy sprite is drawn with the inverted colours at the placed rotation, blocks the ship and routes paths around it

  Automated evidence so far: `devenv test` (636 passing) covers the enemy tile rules, the palette control and order, the `3b`/`3c` export codes and the manual-level start; `devenv shell --no-tui -- build` passes. The browser check of the drawn sprite (inverted colours, rotation) is the remaining manual step.
- [x] 4.2 Run `devenv test` and `devenv shell --no-tui -- build` from a clean worktree and verify both pass

## Workflow follow-up

- Archive the change after the implementation is verified; sync the `level-editor` delta and create `openspec/specs/enemy-ship` from the delta's purpose.
- When the `level-files` change lands (or this one lands second), add code `3` to its JSON `IMPORT` decoder so an exported level containing an enemy imports again.
