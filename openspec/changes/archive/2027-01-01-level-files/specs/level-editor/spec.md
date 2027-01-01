## REMOVED Requirements

### Requirement: Exporting a level as Elm code
**Reason**: Export now downloads a JSON level file instead of printing an Elm `ManualLevel` literal in a text panel for pasting into `manualLevels`.
**Migration**: Use `EXPORT` to download the level's JSON file and `IMPORT` to load a level file back into the editor; the behaviour is replaced by `Exporting a level as a JSON file`.

## ADDED Requirements

### Requirement: Exporting a level as a JSON file

The editor SHALL offer an `EXPORT` control that downloads the current cells as a JSON level file named after the level's name, carrying the level's name, bounding-box originX/originY, cols, rows, start, startRot, station and 2-character tile rows with rotation letters. The editor SHALL NOT validate the level (no reachability, start/station presence or tile-count checks). No text panel or Copy control SHALL be shown.

#### Scenario: Export downloads the level file
- **WHEN** the player activates `EXPORT` in the editor
- **THEN** a JSON file is downloaded whose name, originX, originY, cols, rows, start, startRot, station and tile rows match the editor's cells and name

#### Scenario: Editor accepts incomplete levels
- **WHEN** the cells have no start tile or no station and the player activates `EXPORT`
- **THEN** the file is still produced with those fields at their defaults and no error or warning is shown

### Requirement: Level name field

The editor SHALL carry a level name, shown in the editor and edited through a text input overlay; the name SHALL be used as the exported level's name and file name.

#### Scenario: Player edits the level name
- **WHEN** the player activates the name field in the editor, types a new name and confirms it
- **THEN** the editor's level name becomes that text and is shown in the editor

#### Scenario: Name is used on export
- **WHEN** the level name is `alpha` and the player activates `EXPORT`
- **THEN** the downloaded file is a JSON level whose `name` is `alpha`

#### Scenario: Empty name falls back to a default
- **WHEN** the level name is empty and the player activates `EXPORT`
- **THEN** the file is produced with a non-empty default name and no error is shown

### Requirement: Importing a level file into the editor

The editor SHALL offer an `IMPORT` control that reads a JSON level file and restores it into the editor: its cells, painted tiles with rotations, start, start rotation, station and name, so the level can be edited and exported again. A file that cannot be read as a level SHALL leave the editor unchanged and show an error.

#### Scenario: Imported file restores the editor
- **WHEN** the player imports a previously exported level file
- **THEN** the editor's cells, painted tiles, rotations, start, start rotation, station and name match the file and the editor is drawn with them

#### Scenario: Export then import round-trips
- **WHEN** a level is exported and the downloaded file is imported into a fresh editor
- **THEN** the editor state matches the state at export time

#### Scenario: Invalid file leaves the editor unchanged
- **WHEN** the player picks a file that is not a valid level file
- **THEN** the editor state is unchanged and an error is shown in the editor

#### Scenario: Incomplete level imports without validation
- **WHEN** the imported file has no start or no station
- **THEN** the level is loaded without error and no validation is applied
