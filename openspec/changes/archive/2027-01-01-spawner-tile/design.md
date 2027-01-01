# Design

## Context

See `proposal.md` - Why, and the spec deltas for the behaviour. Current state that shapes the approach:

- `src/Main.elm` is a single module. `Tile` (`547`) is `Empty | Debris | MineableDebris | Ice | Station | FreighterPart PartKind`; the rules over it are `blocksMovement` (`1352`), `rotatable` (`1190`), `tileCode` (`7598`), `manualCodeTile` (`658`), `isMineableTile` (`1024`). `EditorState` (`717`) keeps `tiles : Dict (Int,Int) Tile`, `rots`, `start`, `station`, `armed`, `rot`; `editorKinds` (`767`) is the palette order and `editorPaletteKey` (`6921`) derives keys from the index; `paintEditor` (`6604`) writes a cell; `editorCellCode` (`1206`) emits `tileCode ++ rotLetter` for rotatable tiles. `ManualLevel` (`620`) holds the level grid; `manualTileAt` (`702`) resolves a cell's tile.
- World state: `tileInModelAt` (`4625`) resolves a coordinate from the level grid, `cleared`, `mined` and `placed` (freighter parts). `tick` (`4942`) runs once per submitted turn from `startTick` (`5508`), which also increments `turn`; `evaluate` (`4949`) decides lost/playing after the tick.
- Save: encoder/decoder next to `Persist` handling; the saved run carries the resting state, not transient execution state.
- `src/port.js` draws everything: `renderTileLayer` (`3023`) draws each 2-char code, the editor palette and hover preview in `drawEditor` (`2841`) and `drawEditorPreview` (`2921`); `shipMaskN`/`shipColors` (`170`/`189`) with `rotatedSet` -> `shipMasks` (`273`) are the ship sprite.
- Codes `3` and `4` are unused in the 2-char tile alphabet (`0` unseen, `1` empty, `2` debris, `5` station quadrant, `6` mineable, `7` ice, `8` freighter part, `9` void). Palette keys are the index into `editorKinds` over `["1"..."9","0","-"]`.
- Two in-flight changes (not on main): `enemy-ship-tile` (`.worktrees/enemy-ship-tile`, code `3a`-`3d`, palette key after grid) and `level-files` (`.worktrees/level-files`, JSON export/import of `ManualLevel`).

## Goals / Non-Goals

**Goals:**
- Spawner is a plain `Tile` variant like the other level tiles, so painting, rotation, export and fog of war need no special case.
- Spawning is one pure step inside `tick`, so it needs no timer state, no per-spawner state, and its order is deterministic and testable.
- Spawned objects are runtime state layered on the grid coordinate (spawner stays the grid tile), so the level grid is unchanged by spawning and the number of stacked objects is just a count.

**Non-Goals:**
- No entity list, no per-object movement/health/targeting, no interaction with the blocking `Enemy` tile from `enemy-ship-tile`.
- No per-spawner period, condition or payload; no cap-overflow fallback.
- No spawner in seeded generation or the starting ring.

## Decisions

### Spawner is a `Tile` variant; the spawned objects are a separate runtime layer
`Tile` gains `Spawner`. `blocksMovement Spawner = False`, `rotatable Spawner = True`, `tileCode Spawner = "4"`, `manualCodeTile "4" = Spawner`, `isMineableTile Spawner = False`. Because the tile itself is walkable floor, the spawner is invisible to the movement, path and laser-path rules with no new code path. The rotation rides in the existing `rots : Dict (Int,Int) Int`, so `editorCellCode` emits `4a`-`4d` with no special case.

Spawned objects cannot be a `Tile` because the tile on the coordinate is already the spawner and the ship must be able to share the tile. They live in a new run field `spawned : Dict (Int,Int) Int` — per spawner coordinate, the number of stacked objects. That is all the state the spec needs: the object kind is fixed (enemy ship), the heading is the spawner's tile rotation, and the cap counts objects, so a count is enough.

Alternative: replace the spawner tile with an `Enemy` tile on the first spawn (one-shot dispenser, no new state) — rejected by the user: the spawner is a pad the ship can walk on and the object stacks on it.
Alternative: a `List { coord, kind, heading }` entity list — rejected: nothing reads per-object state yet, and the spec's only object facts are count, coordinate and the spawner's rotation.

### Spawning is a pure step in `tick`, over all spawner cells in row-major order
`tick` (`4942`) gains the spawn step: collect the spawner cells of the level grid (level cells only: `manualTileAt`/`tileInModelAt` is not needed, the spawner never disappears), sort by `y` then `x`, and fold over them adding one object while `total spawned < spawnCap`. `tick` already runs once per submitted turn from `startTick` before `evaluate`, so "every world tick" is exactly that call site and the object appears on the same turn the turn counter advances.

Order matters only at the cap boundary, hence the explicit row-major rule in the spec and a test that two same-row spawners with cap `1` spawn on the lower `x`. Settled in exploration: no condition, no per-spawner timer; each spawner spawns one object per tick.

Alternative: a spawner queue on `Model` with per-spawner counters — rejected: the spec has no per-spawner period, so it would carry state that changes no behaviour.

### `spawnCap` is a `ManualLevel` field with a default in Elm
`ManualLevel` gains `spawnCap : Int`; every existing literal needs the field. Because `manualLevels` is empty and the level-files change is not on main, no compatibility shim is needed on main: the type carries the value directly. A default of `3` is the value a fresh editor level starts with and the value the level-files JSON decoder must use when the field is absent (noted in the proposal as a cross-change item; the decoder lives in that change, not here).

### Editor: append the spawner to the palette, cap control next to the export control
`editorKinds` appends `( EditSpawner, "spawner" )`, so the palette key is derived from the index and every existing key stays put. `paintEditor` needs one entry in the `armedTile` case (`EditSpawner -> Spawner`); the rest of the painting path already handles rotatable tiles. `EditorState` gains `spawnCap : Int` (fresh level: `3`), and the editor frame view gains a small `-`/`+` control pair with the shown value, placed beside the existing editor buttons; the button actions are `editor:cap-dec` / `editor:cap-inc` handled in `editorAction`, clamped `0..9`.

Alternative: a per-spawner cap painted in the tile — rejected by the user: the cap is a map property.

### Renderer: spawner pad under an enemy sprite stack
`renderTileLayer` gains a `code === "4"` branch drawing the pad at `(x, y)` and, for each spawned object on that cell (the frame view carries the per-cell spawned count for visible cells, or `spawned` is sent as part of the world view), the enemy ship sprite at the tile rotation. The enemy sprite is the inverted-colour `shipMaskN` from the `enemy-ship-tile` change; if that change is not on main when this is implemented, the colours table must be added here (proposal cross-change note says which lands second adds code `4`/`3` to the other's decoder/drawer).

## Risks / Trade-offs

- [Two in-flight changes touch the same `Tile` type, palette order, tile-code alphabet and save encoder] → this change takes code `4` and appends its palette entry last; whichever lands second must merge the other's branches. The proposal lists the exact cross-change items.
- [Spawned objects are not blocking, so an enemy sprite the ship can fly through reads as a bug] → intended and specified: stacked objects do not block until enemy behaviour exists.
- [Count-only spawned state loses the object kind] → the kind is fixed (enemy ship) until a payload exists; a later payload change would widen `spawned` to `Dict (Int,Int) (List kind)`.
- [Cap of `0` is a valid level that never spawns] → clamped range `0..9` in the editor makes `0` deliberate; the tick step simply spawns nothing.

## Migration Plan

No data migration: `manualLevels` is empty, no storage key or save version changes. A saved run without `spawned` restores with an empty dict (`Maybe.withDefault Dict.empty` in the decoder). Code `4` and the editor cap default keep existing exported levels valid.
