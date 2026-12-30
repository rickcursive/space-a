# Tasks

## 1. Data model and level-aware world lookup

- [x] 1.1 Add `ManualLevel` type alias, `manualLevels : List ManualLevel` and `editor`/`level : Maybe ManualLevel` fields to `Model`; verify `devenv shell --no-tui -- build` compiles
- [x] 1.2 Replace the five `tileAtWithIndexAt` call sites with a level-aware tile lookup and a `blocksAt` helper that treats out-of-grid coordinates as blocking before the `known` check in `blocked`, `stationBlocked`, `clusterSize` and rendering; verify tests pass (`devenv test`) including new cases: off-grid move blocked, off-grid unseen target blocked, path stays inside grid, seeded runs unaffected
- [x] 1.3 Encode manual-level grid tiles and out-of-grid void in `cellCode`/`tileString`/`mapCellsString` and draw the void in `src/port.js`; verify with a manual-level test that the tile strings encode the level's tiles and void codes as expected

## 2. Manual level runs from the LEVELS screen

- [x] 2.1 Add `ScreenLevels` with its frame view (`ScreenView` kind `levels`, one button per `manualLevels` entry, back button, empty-list text) and wire `"levels"`/`"level:<index>"`/`"back"` in `updateScreen` and `screenName`; verify tests cover opening the screen, back, and the empty list
- [x] 2.2 Implement starting a manual level as a run (ship at level start, grid tiles only, no ring/corridor, standard dialogue/fog/resources/docking); verify tests cover level start state, grid-only tiles, no ring/corridor, fog, submit tick and docking
- [x] 2.3 Give manual-level runs their own save slot: add `level : Maybe String` to `SavedRun`, a second local-storage key and save/load channel (`spacea.level.v1` or a key parameter on the existing ports), load both slots on init, and make `START`/`PLAY AGAIN`/loss/`TITLE` clear and write only the slot of the run that is active; verify tests cover: manual and seeded saves coexisting, no cross-clearing, unknown level name ignored, and title `CONTINUE` unaffected by a manual save
- [x] 2.4 Show CONTINUE on the `LEVELS` row of the saved level and resume that run; starting another level replaces the slot; verify tests cover the CONTINUE row, resuming, and slot replacement
- [x] 2.5 Draw the `LEVELS` screen in `src/port.js` (level rows with their start/CONTINUE controls, back control, empty-list text); verify manual browser check shows the list and buttons are hit-testable

## 3. Level editor state, screen and HUD

- [x] 3.1 Add `ScreenEditor` and editor model (`cols`, `rows`, `tiles`, `start`, `station`, `armed`, `exportOpen`) with open/back handling and 3x3 default; verify tests cover opening from the title, back to title, and the 3x3 initial grid
- [x] 3.2 Implement grid resize controls (`+`/`-` cols and rows, minimum 1) that preserve in-bounds tiles and drop out-of-bounds ones; verify tests cover add column, add row, shrink dropping tiles, and minimum clamp
- [x] 3.3 Implement the palette (`empty`, `debris`, `mineable debris`, `ice`, `station`, `start`) in the editor HUD modelled on the builder catalogue (sprites, digit keys, no names, armed highlight) and digit-key selection; verify tests cover the palette view and digit-key selection
- [x] 3.4 Implement tile tap painting: armed kind painted on tapped tile, empty clears, station paints a 2x2 footprint and clears the old one, start marker moves; verify tests cover each case
- [x] 3.5 Draw the editor screen in `src/port.js`: grid clipped to cols/rows over the world canvas, palette/resize/export HUD hit-testing, and the export text panel; verify manual browser check draws the 3x3 editor and all controls

## 4. Export and title entry

- [x] 4.1 Implement export string generation: an Elm `ManualLevel` literal with name, cols, rows, start, station and 2-character tile rows, produced without any validation; verify tests check the literal matches the editor grid and that incomplete levels (no start/station) still export
- [x] 4.2 Add the `LEVELS` and `LEVEL EDITOR` title buttons to the frame view and title layout in `src/Main.elm` and `src/port.js`; verify tests cover both buttons on the title with and without a saved run
- [x] 4.3 Add an export copy mechanism (clipboard port or DOM overlay textarea) in `src/port.js`; verify the copy button is hit-testable and copies the shown literal in a manual browser check
- [x] 4.4 Update docs/specs as needed for the new screens and verify `devenv test` and `devenv shell --no-tui -- build` pass

## Workflow follow-up

- Archive the change after verification and sync the specs (`openspec-archive-change`).
