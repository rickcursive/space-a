# Tasks

## 1. Spawner tile in the game model

- [x] 1.1 Add `Spawner` to `Tile` in `src/Main.elm` and handle it in `blocksMovement` (`False`), `rotatable` (`True`), `isMineableTile` (`False`), `tileCode` (`"4"`) and `manualCodeTile` (`"4"` → `Spawner`); verify `devenv shell --no-tui -- build` passes with the exhaustive `case` branches
- [x] 1.2 Add `spawnCap : Int` to `ManualLevel` and the editor's fresh level default `3`, and add tests in `tests/GameTest.elm` that a `4a`-`4d` grid cell is a spawner, that a spawner tile is walkable (a queued move onto it succeeds and a path crosses it), that it does not block a laser shot and is not a laser target, that it is hidden while unknown, and that a `ManualLevel` without an explicit cap reads `spawnCap = 3`; verify `devenv test` passes

## 2. Spawner in the level editor

- [x] 2.1 Add `EditSpawner` to `EditorKind`, append `( EditSpawner, "spawner" )` after the last palette entry in `editorKinds`, and map `EditSpawner -> Spawner` in `paintEditor`'s `armedTile`; verify every existing palette key is unchanged and the spawner key is the new last key
- [x] 2.2 Add `spawnCap : Int` to `EditorState` (fresh: `3`), two editor buttons `editor:cap-dec` / `editor:cap-inc` in the frame view with the shown value, and `editorAction` branches clamping to `0..9`; verify the buttons, the shown value and the clamp with tests in `tests/GameTest.elm`
- [x] 2.3 Add tests in `tests/GameTest.elm` that the spawner palette control is present last, that painting a cell with the spawner kind armed at rotation 1 stores a spawner exported as `4b`, that earlier spawners keep their rotation, and that the editor's `spawnCap` is carried into the exported `ManualLevel`; verify `devenv test` passes

## 3. Spawning on the world tick

- [x] 3.1 Add `spawned : Dict (Int,Int) Int` to `Model` and a pure spawn step in `tick` that walks the level's spawner cells in row-major order (`y` then `x`) and adds one object to each while the total spawned count is below the level's `spawnCap`; verify with tests in `tests/GameTest.elm` that one tick adds one object to one spawner, two spawners each add one, an already reached cap spawns nothing, `spawnCap = 1` with two same-row spawners spawns on the lower `x`, and a tick with no spawner changes nothing
- [x] 3.2 Add the spawn to the saved run encoder/decoder (`spawned` per coordinate, `Maybe.withDefault Dict.empty` when absent); verify with tests in `tests/GameTest.elm` that a spawned object survives save → restore, that a restored run does not spawn an extra object without a tick, and that a save without the field restores with no spawned objects and is accepted

## 4. Spawner sprite in the renderer

- [x] 4.1 Add the spawner pad sprite and the editor palette control drawing for `p.id === "spawner"` in `src/port.js` (`drawEditor`), plus the hover preview in `drawEditorPreview`; verify the in-browser editor shows the pad in the palette and the rotated hover preview
- [x] 4.2 Add a `code === "4"` branch in `renderTileLayer` that draws the pad and one enemy ship sprite per spawned object on that cell at the tile's rotation (using the inverted-colour enemy ship table; add it here if `enemy-ship-tile` is not on main yet), with the spawned count for visible cells carried in the world view; verify in the browser that a spawner tile shows the pad before spawning and the enemy sprite on it after a tick

## 5. Integration checks

- [x] 5.1 Run `devenv test` and `devenv shell --no-tui -- build` and verify both pass
- [ ] 5.2 Manual browser check (`devenv shell --no-tui -- dev`): paint a spawner at rotation 1 and set the cap to 2, export the level, play it, submit turns and confirm one enemy sprite appears per tick until the cap, the ship can walk onto the spawner tile, and the spawner is drawn with its pad and enemies after a reload

## Workflow follow-up

- Archive the change after the implementation is verified; sync the `level-editor`, `world-grid` and `state-persistence` deltas and create `openspec/specs/spawner` from the delta's purpose.
- When the `enemy-ship-tile` or `level-files` change lands (or this one lands second), merge the palette order (spawner after enemy), keep code `3` (enemy) and `4` (spawner) distinct in the JSON decoder, and add `spawnCap` with default `3` to the JSON decoder.
