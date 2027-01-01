# Proposal

## Why

Authored levels can hold static terrain and one static enemy ship, but nothing in a level appears later or changes over time. The spawner tile gives level authors a way to place a dispenser that creates objects (first: the enemy ship) on each turn, bounded by a per-level cap, so levels get an open-ended threat instead of a fixed arrangement.

## What Changes

- A new **spawner** tile kind: a walkable floor tile placed in the level editor whose rotation is the heading of the objects it spawns. The level editor palette gains a `spawner` control (appended after the grid kind, so existing digit keys are unchanged); painting places a spawner with the editor rotation; hover preview and palette control preview it rotated.
- The manual-level tile alphabet gains code `4` with the rotation letter (`4a`-`4d`). (`3a`-`3d` is claimed by the in-flight `enemy-ship-tile` change, so this change takes the remaining free code `4`.)
- **Spawning on the world tick**: on every world tick (once per submitted turn), each spawner tile in the level's grid adds one object onto its own tile — stacked, the spawner tile and the spawned objects share the coordinate. Spawners are considered in row-major coordinate order. Spawned objects do not block the ship, path finding or the laser path, and the ship may stand on a spawner tile when an object spawns there (it shares the tile). The first spawned object kind is the enemy ship sprite (inverted player ship) drawn at the spawner's rotation.
- **Map-wide spawn cap**: a new `spawnCap` level property (`ManualLevel` field, default `3`), set in the level editor with a `-`/`+` control. It caps the total number of objects spawned on the map, not any single spawner. When the cap is reached, spawners skip spawning.
- Spawned objects are run state: per-spawner-coordinate counts that ride in the run save and are restored on reload.

Out of scope (deliberately deferred):

- No per-spawner period, timer, condition or payload: every spawner spawns every tick and always the same object kind (enemy ship). No sending objects to a spawner, no choosing the object per spawner.
- No cap-overflow fallback: when the cap is reached the spawner idles; "already spawned enemies get an extra move" belongs to the enemy behaviour change.
- The blocking `Enemy` tile from the in-flight `enemy-ship-tile` change is a separate, editor-placed static tile; spawned objects are not that tile and do not block.
- No spawner in seeded runs or the starting ring; spawners exist only where a manual level places them.
- Spawned objects cannot be targeted, mined or destroyed, and there is no per-object movement, health or attack.

## Capabilities

### New Capabilities
- `spawner`: the spawner tile in a manual level: its tile rules, its 2-character tile code, the per-tick spawning rule, the map-wide spawn cap and the persistence of spawned objects.

### Modified Capabilities
- `level-editor`: the "Editor HUD palette of known tile kinds" requirement gains the spawner control, the "Editor palette rotates placeable tiles" requirement lists the spawner among the rotatable kinds, the "Manual level format and list" requirement's code alphabet gains `4a`-`4d` and the `spawnCap` field, and a new requirement covers the editor's spawn cap control.
- `world-grid`: the "Tile kinds" requirement gains the spawner tile kind.
- `state-persistence`: the saved run now carries the spawned objects per spawner coordinate, and a save predating the spawner restores with no spawned objects.

## Impact

- `src/Main.elm`: `Tile` gains `Spawner`; `EditorKind` gains `EditSpawner`; `editorKinds` appends `( EditSpawner, "spawner" )`; `paintEditor` maps `EditSpawner -> Spawner`; `tileCode Spawner = "4"`, `manualCodeTile "4" = Spawner`, `rotatable Spawner = True`, `blocksMovement Spawner = False`; `ManualLevel` gains `spawnCap : Int`; `EditorState` gains `spawnCap` and the editor HUD gains the cap control; `Model` gains `spawned : Dict (Int,Int) Int`; `tick` runs the spawn step; save encoder/decoder carry `spawned`.
- `src/port.js`: palette control for `spawner`, hover preview, a `code === "4"` branch in `renderTileLayer` drawing the spawner floor pad plus each spawned enemy ship sprite at the tile rotation; the editor cap control drawn by `drawEditor`.
- `tests/GameTest.elm`: spawner palette/paint/code tests, one-object-per-tick per spawner tests, row-major order and cap tests, walkable/ship-sharing tests, save round-trip of `spawned`, and editor cap control tests.
- Cross-change notes: the in-flight `enemy-ship-tile` change claims code `3a`-`3d` and palette key `8` (enemy after grid) — the spawner takes code `4` and the palette key after the enemy's; the in-flight `level-files` change adds a JSON encoder/decoder for `ManualLevel` that must carry `spawnCap` (tolerant default `3`) and accept code `4`.
