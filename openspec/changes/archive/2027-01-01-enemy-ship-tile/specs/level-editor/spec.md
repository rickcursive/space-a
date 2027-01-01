# Spec Delta

## MODIFIED Requirements

### Requirement: Editor HUD palette of known tile kinds

The editor HUD SHALL present a palette of the tile kinds that can be placed: empty, debris, mineable debris, ice, the station anchor, the ship start, the enemy ship and the grid (cell removal) kind. The palette SHALL use the builder catalogue style: one control per kind showing its world sprite at real tile size (rotated to the editor rotation for rotatable kinds) and its key, with no name text, and the selected kind highlighted. Selecting a palette control, its key or `R`/rotate SHALL arm or rotate as defined.

#### Scenario: Palette shows the sprite controls
- **WHEN** the level editor is shown
- **THEN** the HUD draws one control per palette kind with its sprite and digit key and no kind name, and the empty kind is selected

#### Scenario: Digit key selects a palette kind
- **WHEN** the editor is shown and the player presses the digit key of the debris control
- **THEN** the debris kind becomes the armed palette kind and its control is highlighted

#### Scenario: Palette offers the enemy ship control
- **WHEN** the level editor is shown
- **THEN** the HUD draws an enemy palette control whose sprite uses the player ship shape with inverted colours, and activating it arms the enemy kind

### Requirement: Editor palette rotates placeable tiles

The editor SHALL carry the builder's rotate control (rotate-arrow icon) and the `R` key, both advancing a global editor rotation through four quarter-turns (0..3). Debris, mineable debris, ice, the ship start and the enemy ship SHALL be placed with that rotation, previewed rotated in their palette control and the hover preview, and exported with it so manual-level play uses the same rotation, start heading and enemy heading.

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

#### Scenario: Enemy is placed with the editor rotation
- **WHEN** the rotation is 2 and the player taps a cell in the cell set with the enemy kind armed
- **THEN** that cell holds an enemy tile exported as `3c`, and the earlier enemy tiles keep their own rotation

### Requirement: Manual level format and list

A manual level SHALL hold a name, bounding-box originX/originY, cols, rows, start, startRot, station and a tile grid of 2-character codes: `9x` void (blocking), `1s`-`1v` start with rotation, `2a`-`2d`/`6a`-`6d`/`7a`-`7d` rotated debris/mineable/ice, `3a`-`3d` rotated enemy ship, `5x` station quadrant, `8x` freighter part, `10` empty. Levels SHALL live in `manualLevels : List ManualLevel` in code.

#### Scenario: Pasted literal joins the level list
- **WHEN** an exported `ManualLevel` literal is added to `manualLevels` in the codebase and the game is built
- **THEN** the new level appears on the `LEVELS` screen under its name
