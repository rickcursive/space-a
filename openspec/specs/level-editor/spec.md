# level-editor Specification

## Purpose

Lets the player design manual levels in a built-in editor and export them as Elm code that becomes part of the game.

## Requirements

### Requirement: Level editor entry on the title screen
The title screen SHALL offer a `LEVEL EDITOR` button that opens the level editor screen without starting a run, and the editor SHALL be reachable only from the title screen.

#### Scenario: LEVEL EDITOR opens the editor
- **WHEN** the title screen is shown and the player activates `LEVEL EDITOR`
- **THEN** the level editor screen is shown with a fresh 3x3 level and no run is in progress

#### Scenario: Leaving the editor returns to the title
- **WHEN** the level editor is shown and the player activates its back control
- **THEN** the title screen is shown again and no run has started and no saved run is changed

### Requirement: Editor grid is a sparse set of cells starting 3x3

The editor SHALL hold its board as a set of cell coordinates, initially the 3x3 block `(0,0)` to `(2,2)`. With the empty kind armed, tapping outside the set adds only that single cell. With the grid kind armed, tapping a cell removes only that cell (and its tile, start or station); the last cell cannot be removed. The view SHALL center once on open and pan only by middle-button drag (or two-finger touch drag), never recentering automatically.

#### Scenario: Editor starts with the 3x3 cells
- **WHEN** the level editor is opened
- **THEN** the cell set is exactly the 9 coordinates `(0,0)` to `(2,2)`

#### Scenario: Tapping empty outside the grid adds one cell
- **WHEN** the empty kind is armed and the player taps the coordinate `(-2, 0)` outside the current cells
- **THEN** only `(-2, 0)` is added to the cell set and no other cell changes

#### Scenario: Grid kind removes a single cell
- **WHEN** the grid kind is armed and the player taps a cell holding a painted tile
- **THEN** that cell and its tile are removed and no other cell changes

#### Scenario: The last cell cannot be removed
- **WHEN** the cell set has one cell and the grid kind taps it
- **THEN** the cell set is unchanged

#### Scenario: The view pans only by middle-button drag
- **WHEN** the player middle-drags in the editor
- **THEN** the view origin moves by the drag delta in tiles and no cell is added or removed

### Requirement: Editor HUD palette of known tile kinds

The editor HUD SHALL present a palette of the tile kinds that can be placed: empty, debris, mineable debris, ice, the station anchor, the ship start, the grid (cell removal) kind and the spawner. The palette SHALL use the builder catalogue style: one control per kind showing its world sprite at real tile size (rotated to the editor rotation for rotatable kinds) and its key, with no name text, and the selected kind highlighted. Selecting a palette control, its key or `R`/rotate SHALL arm or rotate as defined. The spawner SHALL be appended last so the keys of the existing kinds are unchanged.

#### Scenario: Palette shows the sprite controls
- **WHEN** the level editor is shown
- **THEN** the HUD draws one control per palette kind with its sprite and digit key and no kind name, and the empty kind is selected

#### Scenario: Digit key selects a palette kind
- **WHEN** the editor is shown and the player presses the digit key of the debris control
- **THEN** the debris kind becomes the armed palette kind and its control is highlighted

#### Scenario: Spawner is the last palette control
- **WHEN** the level editor is shown
- **THEN** the spawner control is drawn after the grid control and every other palette kind keeps the key it had before

### Requirement: Painting tiles in the editor

With a tile palette kind armed, tapping a cell in the cell set SHALL paint that cell with the armed kind; empty clears the cell's tile and a tap outside the cell set is ignored. The station paints a 2x2 footprint anchored at the cell (needing all four cells in the set) and clears other content inside it. The start marker is single and moves when repainted.

#### Scenario: Tapping paints the armed kind
- **WHEN** the mineable debris kind is armed and the player taps tile `(1,1)`
- **THEN** tile `(1,1)` is painted as mineable debris and no other tile changes

#### Scenario: Empty clears a painted tile
- **WHEN** the empty kind is armed and the player taps a tile holding ice
- **THEN** that tile becomes empty

#### Scenario: Station paints a 2x2 footprint
- **WHEN** the station kind is armed and the player taps tile `(1,1)` of a grid large enough to hold it
- **THEN** the tiles `(1,1)`, `(2,1)`, `(1,2)` and `(2,2)` hold the station and the earlier station footprint is cleared

#### Scenario: Start marker moves when repainted
- **WHEN** the start kind is armed and the player taps tile `(2,2)` while the start marker was at `(0,0)`
- **THEN** the start marker is at `(2,2)` and `(0,0)` no longer holds it

### Requirement: Editor palette rotates placeable tiles

The editor SHALL carry the builder's rotate control (rotate-arrow icon) and the `R` key, both advancing a global editor rotation through four quarter-turns (0..3). Debris, mineable debris, ice, the ship start and the spawner SHALL be placed with that rotation, previewed rotated in their palette control and the hover preview, and exported with it so manual-level play uses the same rotation, start heading and spawn heading.

#### Scenario: Rotate control cycles the rotation
- **WHEN** the editor is shown and the player activates the rotate control four times
- **THEN** the editor rotation reads 0, 1, 2, 3 and returns to 0

#### Scenario: R key rotates like the control
- **WHEN** the editor is shown and the player presses `R`
- **THEN** the editor rotation advances one quarter-turn the same as the rotate control

#### Scenario: Palette previews the chosen rotation
- **WHEN** the editor rotation is changed
- **THEN** every rotatable palette control's sprite is drawn with that rotation

#### Scenario: Placed rotatable tiles keep their rotation
- **WHEN** the rotation is 1 and the player taps a cell with debris armed
- **THEN** that cell stores debris with rotation 1, while tiles placed earlier keep their own rotation

#### Scenario: The ship start heading comes from the start rotation
- **WHEN** a manual level is started and its `startRot` is 2
- **THEN** the ship begins facing west

#### Scenario: A placed spawner keeps its rotation
- **WHEN** the rotation is 2 and the player taps a cell with the spawner kind armed
- **THEN** that cell stores a spawner with rotation 2, exported as `4c`, and earlier spawners keep their own rotation

### Requirement: Exporting a level as Elm code

The editor SHALL offer an `EXPORT` control that produces an Elm `ManualLevel` literal for the current cells (name, bounding-box originX/originY/cols/rows, start, startRot, station, 2-character tile rows with rotation letters) in a text panel with a Copy control. The editor SHALL NOT validate the level (no reachability, start/station presence or tile-count checks).

#### Scenario: Export shows the level literal
- **WHEN** the player activates `EXPORT` in the editor
- **THEN** a text panel shows an Elm `ManualLevel` literal whose origin, cols, rows, start, startRot, station and tile rows match the editor's cells

#### Scenario: Editor accepts incomplete levels
- **WHEN** the cells have no start tile or no station and the player activates `EXPORT`
- **THEN** the literal is still produced and no error or warning is shown

### Requirement: Manual level format and list

A manual level SHALL hold a name, bounding-box originX/originY, cols, rows, start, startRot, station, an optional `spawnCap` (default `3`) and a tile grid of 2-character codes: `9x` void (blocking), `1s`-`1v` start with rotation, `2a`-`2d`/`6a`-`6d`/`7a`-`7d` rotated debris/mineable/ice, `4a`-`4d` rotated spawner, `5x` station quadrant, `8x` freighter part, `10` empty. Levels SHALL live in `manualLevels : List ManualLevel` in code.

#### Scenario: Pasted literal joins the level list
- **WHEN** an exported `ManualLevel` literal is added to `manualLevels` in the codebase and the game is built
- **THEN** the new level appears on the `LEVELS` screen under its name

#### Scenario: A level without a spawn cap uses the default
- **WHEN** a `ManualLevel` literal omits `spawnCap` and the level is played
- **THEN** the level's spawn cap is `3`

#### Scenario: Spawner cells round-trip through export
- **WHEN** the editor holds a spawner at rotation 1 in a cell and the level is exported
- **THEN** the grid holds `4b` at that cell and the exported level carries the editor's `spawnCap`

### Requirement: LEVELS screen lists manual levels
The title screen SHALL offer a `LEVELS` button that opens a `LEVELS` screen listing every manual level in code by name, with a start control for each one, plus a CONTINUE control on the row of the level held in the saved manual-level slot, and a control to return to the title screen without starting a run. When no manual level exists the screen SHALL state that there are no levels and offer only the return control.

#### Scenario: LEVELS lists the manual levels
- **WHEN** the title screen is shown and the player activates `LEVELS`
- **THEN** the `LEVELS` screen lists every manual level by name with a start control for each and a back control

#### Scenario: Back returns to the title
- **WHEN** the `LEVELS` screen is shown and the player activates the back control
- **THEN** the title screen is shown and no run has started

#### Scenario: Empty level list
- **WHEN** the `LEVELS` screen is shown and no manual level exists
- **THEN** the screen states that there are no levels and offers only the back control

### Requirement: Editor spawn cap control

The editor SHALL carry the level's `spawnCap` (the map-wide spawn cap) and present a control pair to lower and raise it by one, clamped between `0` and `9`, showing the current value. The cap SHALL be exported as the level's `spawnCap` and restored on import.

#### Scenario: Cap control shows the cap
- **WHEN** the level editor is shown
- **THEN** the cap control shows the level's spawn cap value (`3` for a fresh level)

#### Scenario: Raising the cap
- **WHEN** the player activates the cap's raise control
- **THEN** the level's spawn cap increases by one and the shown value updates

#### Scenario: Cap clamps at the limits
- **WHEN** the spawn cap is `9` and the player activates the raise control, or the cap is `0` and the player activates the lower control
- **THEN** the spawn cap stays at `9` or `0` respectively

#### Scenario: Cap is exported with the level
- **WHEN** the spawn cap is `5` and the player activates `EXPORT`
- **THEN** the exported level carries `spawnCap = 5`
