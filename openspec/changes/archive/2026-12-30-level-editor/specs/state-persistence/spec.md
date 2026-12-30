# Spec Delta

## ADDED Requirements

### Requirement: Manual level save slot is separate from the seeded save
The game SHALL persist the run of the last played manual level in its own save slot under a local-storage key separate from the seeded run's save, and SHALL NOT allow either slot to overwrite or clear the other. The manual-level slot SHALL hold the level's name along with the run state, and SHALL be rejected or ignored when the level name no longer resolves to a manual level in code. Both slots SHALL follow the existing save points, versioned/tolerant decoding and payload rules.

#### Scenario: Seeded and manual saves coexist
- **WHEN** a seeded run is saved and then a manual level is played and saved
- **THEN** both saves exist and neither has overwritten the other

#### Scenario: Starting a manual level keeps the seeded save
- **WHEN** the title screen shows `CONTINUE` for a saved seeded run and the player starts a manual level and saves it
- **THEN** the seeded save is unchanged and the title screen still offers `CONTINUE`

#### Scenario: Starting a seeded run keeps the manual level save
- **WHEN** the player activates `START` on the title screen while a manual level run is saved
- **THEN** the seeded run starts and the manual level save is unchanged

#### Scenario: Manual level save records the level name
- **WHEN** a manual level run is saved
- **THEN** the stored value includes the level's name and restoring it resumes that level's grid

#### Scenario: Unknown level name is ignored
- **WHEN** the manual level save names a level that is no longer in `manualLevels`
- **THEN** the save is ignored without error and the `LEVELS` screen offers no CONTINUE

#### Scenario: Clearing a manual level run clears only its slot
- **WHEN** a manual level run is lost or the player activates `TITLE` on its result screen
- **THEN** the manual level save is removed and the seeded save is unchanged

### Requirement: Manual level CONTINUE from the LEVELS screen
The `LEVELS` screen SHALL show a start control for every manual level and, on the row of the level that matches the saved manual-level slot, a separate CONTINUE control that resumes that level's saved run. Activating a level's start control SHALL start that level fresh and replace the manual-level slot.

#### Scenario: Saved level offers CONTINUE on its row
- **WHEN** the `LEVELS` screen is shown and the manual-level slot holds a saved run for level `alpha`
- **THEN** the row for `alpha` shows both a start control and a CONTINUE control, and the other rows show only their start control

#### Scenario: CONTINUE resumes the manual level
- **WHEN** the player activates CONTINUE on the saved level's row
- **THEN** the playing screen is shown with that level's saved run state restored

#### Scenario: Starting another level replaces the slot
- **WHEN** the manual-level slot holds a saved run for level `alpha` and the player starts level `beta`
- **THEN** `beta` begins fresh and the manual-level slot now refers to `beta`

## MODIFIED Requirements

### Requirement: Saved run state on reload
The game SHALL persist the active seeded run in browser local storage after each turn has fully resolved, and the saved run SHALL be restorable across a page reload, tab close or browser restart. Persistence SHALL NOT change game rules; a restored run SHALL behave as the same run would have without the reload. The saved run SHALL include the freighter parts placed by the player so a restored world keeps them, and every upgrade track including the mining laser level. The seeded save SHALL NOT be touched by starting, saving or clearing a manual-level run.

#### Scenario: A finished turn is saved
- **WHEN** a turn finishes resolving (its last execution phase completes and the run is not lost)
- **THEN** the run's resting state is written to local storage

#### Scenario: Reload does not restart the game
- **WHEN** the player reloads the page after at least one resolved turn
- **THEN** the title screen offers `CONTINUE` and activating it resumes the run at that resting state

#### Scenario: Restored world matches the seed
- **WHEN** a saved run is restored
- **THEN** world tiles, corridor, the station anchor, cleared footprints and station hop count, known and collected tiles, every mined tile's remaining hit cycles and every placed freighter part match the run before the reload

#### Scenario: Saved resources and progress are restored
- **WHEN** a saved run is restored
- **THEN** ship position and heading, fuel, oxygen, turn counter, scrap, upgrades (fuel tank, oxygen tank, action slots, scanner and mining laser), known and collected tiles, station hop count, status, and the saved screen and tutorial step are the values the run had when saved

#### Scenario: Placed freighter parts survive a reload
- **WHEN** a saved run with placed freighter parts is restored
- **THEN** every placed part is present at its coordinate with its part kind and its placed rotation, and the world tiles, minimap and full map draw them as freighter parts

#### Scenario: A save without a laser level restores level 0
- **WHEN** a saved run predating the mining laser track is restored
- **THEN** the restored run has the mining laser at level 0

#### Scenario: Manual level play leaves the seeded save alone
- **WHEN** a seeded run is saved and the player later plays, saves, loses or quits a manual level run
- **THEN** the seeded save is unchanged and title `CONTINUE` still resumes the seeded run

### Requirement: Save cleared on run end and title
The saved run SHALL be cleared when a run ends by losing (fuel or oxygen reaches zero away from the station), when the player returns to the title screen from the result screen, and when a new run starts from `START` or `PLAY AGAIN`. Quitting to the title screen from the escape menu SHALL NOT clear the saved run. A fresh page load SHALL NOT start with the debug overlay saved; the debug overlay setting remains non-persistent. Clearing applies to the save slot of the run that ended: a seeded run ending clears only the seeded save, and a manual-level run ending clears only the manual-level save.

#### Scenario: Run end clears the save
- **WHEN** a run reaches the result screen (lost with fuel or oxygen at zero)
- **THEN** the saved run is removed and the title screen shows no `CONTINUE`

#### Scenario: TITLE clears the save
- **WHEN** the player activates `TITLE` on the result screen
- **THEN** the saved run is removed

#### Scenario: Escape menu quit keeps the save
- **WHEN** the player activates `QUIT TO TITLE` on the escape menu during a saved run
- **THEN** the saved run is kept and the title screen offers `CONTINUE`

#### Scenario: New run replaces the save
- **WHEN** the player activates `START` or `PLAY AGAIN`
- **THEN** any older seeded save is discarded and the new run becomes the saved run

#### Scenario: Manual level end clears only the manual save
- **WHEN** a manual level run reaches the result screen and the player activates `TITLE`
- **THEN** the manual-level save is removed and any seeded save is unchanged

#### Scenario: Debug overlay is not restored
- **WHEN** a saved run is restored after the debug overlay was enabled before the reload
- **THEN** the debug overlay starts disabled again
