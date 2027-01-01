# Design

## Context

See `proposal.md` - Why. Current state that shapes the approach:

- `src/Main.elm` is a single module. `Tile` (`547`) is `Empty | Debris | MineableDebris | Ice | Station | FreighterPart PartKind`; the rules over it are `blocksMovement` (`1352`), `rotatable` (`1190`), `tileCode` (`7598`) and `manualCodeTile` (`658`). `EditorState` (`717`) keeps `tiles : Dict (Int,Int) Tile`, `rots`, `start`, `station`; `paintEditor` (`6604`) writes a cell; `editorCellCode` (`1206`) emits `tileCode ++ rotLetter` for rotatable tiles.
- `src/port.js` draws everything (world tiles in `renderTileLayer` `3023`, editor palette and hover preview in `drawEditor` `2841` and `drawEditorPreview` `2921`). The ship sprite is `shipMaskN` (`170`) with `shipColors` (`189`), rotated by `rotatedSet` into `shipMasks` (`273`) and drawn with `drawMask(mask, colors, x, y)`.
- The 2-char tile alphabet is `0` unseen, `1` empty, `2` debris, `5` station quadrant, `6` mineable, `7` ice, `8` freighter part, `9` void; `3` and `4` are unused.
- The proposed `level-files` change (not on main) adds a JSON `IMPORT` decoder that parses the same 2-char codes back into editor state.

## Goals / Non-Goals

**Goals:**
- The enemy is a plain `Tile` variant, so every existing rule over tiles applies to it without a new code path in the run loop.
- One sprite definition: the enemy reuses `shipMaskN`/`shipMasks` and differs only by its colour table.

**Non-Goals:**
- No enemy entity list, no per-enemy state, no health, no AI, no new save field.
- No enemy in seeded generation or the starting ring.

## Decisions

### The enemy is a `Tile` variant, not a separate entity list
`Tile` gains `Enemy`. `blocksMovement Enemy = True`, `rotatable Enemy = True`, `tileCode Enemy = "3"`, `manualCodeTile "3" = Enemy`. The tile's rotation rides in the same `rots : Dict (Int,Int) Int` the debris uses, so `editorCellCode` emits `3a`-`3d` with no special case, and manual-level play reads the rotation back through `cellCode`'s existing `rotatable` branch.

This costs nothing in the rules: movement, path finding, fog of war (an enemy is hidden until its cell is known, like debris, because visibility is per-cell and not per-tile-kind) and the laser target filter (which only accepts mineable tiles) all already treat an unknown blocking tile correctly.

Alternative: a separate `enemies : List Coord` entity like `start`/`station`, non-blocking and drawn over tiles — rejected in exploration: it needs its own editor kind, paint branch, export field, grid code and import path, and the run loop would have to check it in movement, path finding and laser aiming; it also has no code to survive the level grid.

### Inverted colours: a second colour table over the same mask
`enemyShipColors` mirrors `shipColors` key for key with the reds and cyans swapped: hull red `#e0504a`/`#9c2f33`/`#ff9a8a` become cyan/teal (`#3ec9d6`, `#1f6f80`, `#9af0f4`), the cyan cockpit `#7fd8ff` becomes a warm red (`#ff6a6a`), the pale highlight `#f4f8ff` becomes a pale warm (`#fff0e8`), and the `#0e141f` outline stays so the sprite still reads as a dark-outlined craft on the dark grid. `drawMask` already takes a colour table per call, so the enemy is `drawMask(enemyShipColors[mask], shipMasks[rot], x, y)` — no second mask, no per-pixel blending.

Alternative: compute the inverse colour at runtime (swap R and B channels) — rejected: `drawMask` resolves colours once per mask char through a map, so a derived table is more code than writing the six hex values, and hand-picked tones keep the sprite readable rather than muddy.

### Palette key order: append after `grid`
`editorKinds` (`767`) is ordered and `editorPaletteKey` (`6921`) derives each control's key from its index in that list (`1..0 -`). Appending `( EditEnemy, "enemy" )` after `( EditGrid, "grid" )` gives the enemy key `8` and leaves every existing key where it was, so existing levels and habits are untouched. `editorKinds` is also the source of the palette controls and the `editorKindFromId`/`editorKindId` lookups, so the new kind appears in the HUD with no other change.

### Editor painting and preview
`paintEditor` (`6604`) already routes every non-special armed kind through `armedTile` and writes `tiles` + `rots` for rotatable tiles, so the enemy needs one entry in that `case` (`EditEnemy -> Enemy`) and no new branch. Painting an enemy on a station cell is refused because `tileForEditor` renders station cells as `Station` regardless of `ed.tiles`, and painting the station over an enemy clears it (`clearedTiles`), the same as debris.

### World drawing
`renderTileLayer` gains a `code === "3"` branch: `drawMask(shipMasks[rotKey(letterRot || 0)], enemyShipColors, x, y)`. The `letterRot` value is already parsed from the second character for every tile at the top of the loop, so the enemy needs no new parsing.

## Risks / Trade-offs

- [The enemy tile is opaque to the laser, so a player who expects to shoot it is surprised] → the spec states laser does not target it; a later enemy-combat change adds health and laser damage.
- [An enemy tile is indistinguishable from debris to the movement and path rules, so it can wall off a level] → intended and identical to debris; the editor shows the sprite so the author sees it.
- [Import of a level file with an enemy tile loses the enemy] → the `level-files` `IMPORT` decoder must gain code `3`; noted in the proposal, to be done when the second of the two changes lands.

## Migration Plan

No data migration: `manualLevels` is empty, no save field changes, no storage key changes. Existing exported literals and saved manual-level runs decode unchanged because code `3` was previously unused.
