# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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
