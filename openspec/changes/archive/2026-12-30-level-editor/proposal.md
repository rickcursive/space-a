# Proposal

## Why

Every run is currently generated from a random seed, so levels cannot be designed, shared or tuned by hand. A built-in level editor lets the player lay out a map from the existing tiles and export it as Elm code that becomes a playable level in the game.

## What Changes

- Title screen gains a `LEVELS` button and a `LEVEL EDITOR` button.
- New `LEVELS` screen lists the manual levels defined in code (`manualLevels : List ManualLevel` in `src/Main.elm`) and starts one on activation.
- New `LEVEL EDITOR` screen: a manual-level canvas starting as a 3x3 grid whose column and row counts can be increased and decreased in real time, with a builder-style HUD (sprite buttons, no names) placing the known tile kinds — empty, debris, mineable debris, ice — plus the station anchor and the ship start tile. Each tile is painted by tapping it with the armed palette kind.
- `EXPORT` produces an Elm `ManualLevel` literal (name, cols, rows, start, station, tile rows using the existing 2-char tile encoding) that the player copies into the `manualLevels` list in `src/Main.elm`.
- Manual levels replace seeded world generation: no seeded tiles, no starting ring and no corridor; tile content comes only from the level's grid. Out-of-grid coordinates block movement and paths (including the station glide) like debris does. Fog of war, scanning, fuel, oxygen, mining, docking and freighter building rules are unchanged.
- Editor performs no level validation (no reachability, start/station presence or tile-count checks); levels are valid at the creator's discretion.
- Manual-level runs use their own save slot separate from the seeded open-world save: the last played manual level run (level name + run state) is persisted under its own local-storage key and is resumed from the `LEVELS` screen, never clobbering or being clobbered by the seeded `CONTINUE` save.
- Seeded runs (`START`, `PLAY AGAIN`) stay unchanged.

## Capabilities

### New Capabilities
- `level-editor`: title-screen entry, the editor screen with its resizable grid, palette HUD, tile placement, export to Elm code, and the manual-level format and list.
- `manual-levels`: starting a manual level from the `LEVELS` screen and its runtime world rules (grid-defined tiles only, out-of-grid blocking, unchanged fog, resources and build rules).

### Modified Capabilities
- `game-flow`: the title screen additionally offers `LEVELS` and `LEVEL EDITOR`, and the `LEVELS` screen starts a manual level.
- `world-grid`: a manual level's grid replaces seed-derived tile content, ring and corridor; out-of-grid coordinates are blocking.
- `state-persistence`: a second, independent save slot holds the last played manual-level run so manual and seeded saves do not overwrite each other.

## Impact

- `src/Main.elm`: `ManualLevel` type and `manualLevels` list, new `Screen` variants and title buttons, tile lookup (`tileAtWithIndexAt` and its callers in `blocked`, `stationBlocked`, `clusterSize`, `cellCode`), path finding, editor state, update branches, export string builder.
- `src/port.js`: drawing the editor screen, its grid, palette HUD and the export text panel; rendering out-of-grid void and editor tiles; a second local-storage key and save/load channel for the manual-level save slot.
- `tests/GameTest.elm`: tests for the editor, the manual level rules, the new title buttons and the separate manual-level save.
- Specs: new `level-editor` and `manual-levels`, deltas for `game-flow`, `world-grid` and `state-persistence`.
