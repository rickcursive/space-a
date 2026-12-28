# Proposal

## Why

Spacea currently has no way for the player to author anything in the open world: scrap only feeds refuelling and station upgrades, and the run has no persistent construction the player chooses where to put. Adding a freighter the player assembles out of hull parts, tile by tile, anywhere in the known map gives scrap a third sink and makes the world something the player shapes. The builder must stay inside the existing cockpit interface (no new screen, no new DOM controls) so the game stays one clean pixel-art canvas.

## What Changes

- New build mode toggled from the cockpit HUD (`BUILD` button, key `B`) while playing with an empty queue, no execution, no dialogue and no tutorial; the cockpit HUD swaps its ability row for a builder HUD: a catalogue of hull parts (Cockpit 8, Hull 3, Engine 12, Cargo 5 scrap) plus the placed counter and an `EXIT` control. Submit in the builder HUD ends the turn (oxygen −1) and stays in build mode, resetting the per-turn placement budget.
- Placement is immediate on tap of a known tile: overwrites any known non-station tile, deducts the part price, counts against the action limit (placements per turn), and is rejected on the ship's tile, station tiles, existing freighter tiles, unseen tiles and non-adjacent tiles. The first part may be placed anywhere known; every later part must be orthogonally adjacent to an existing freighter part.
- Freighter parts become a new world tile kind that blocks ship movement, is drawn on the world canvas, minimap and full map, and is stored in the run save.
- The station glide destination search avoids placed freighter tiles so the station never lands on a part.
- No removal, no moving, no launch/win condition yet; the run objective is unchanged.

## Capabilities

### New Capabilities
- `freighter-build`: build mode entry/exit and its builder HUD contract, the part catalogue and scrap pricing, immediate placement rules (tile eligibility, adjacency graph check, per-turn placement budget, overwrite and ship-tile ban), turn ending from build mode, and rendering of freighter part tiles in the world, minimap and full map.

### Modified Capabilities
- `world-grid`: add freighter part as a tile kind resolved from the player-placed map, ahead of seeded content and behind cleared/station precedence.
- `station-hub`: the station glide destination and path rule treats placed freighter tiles as blocked so the station never lands on a part.
- `canvas-hud`: the bottom cockpit HUD gains the `BUILD` control and the builder HUD variant (catalogue row, placed counter, `EXIT`, Submit), with pointer routing and hit-testing for it; `BUILD` is disabled while a turn executes, the queue is non-empty, the dialogue or tutorial is active, or the game is not playing.
- `world-map`: minimap and full map draw the freighter part tile kind using the shared fog-honest tile code.
- `state-persistence`: the placed freighter parts are saved and restored with the run; save version bumped to 5.

## Impact

- `src/Main.elm`: `Model` (build mode, placed parts, per-turn placement budget), `baseTileAt`/`tileAtWithIndexAt`, `blocksMovement`, `cellCode`/`tileCode`, save encode/decode and version, `hudMessage`, `update`, `hudView`/`drawView`, station glide BFS.
- `src/port.js`: builder HUD layout and drawing, part sprites and tile rendering (`renderTileLayer`, `drawMinimapTile`), pointer routing and hit-testing for the builder HUD.
- `tests/GameTest.elm`: new tests for placement rules, graph check, budget, save round trip and HUD state.
- Existing openspec specs listed above receive delta specs.
