# Spec Delta

## MODIFIED Requirements

### Requirement: Saved run state on reload
The game SHALL persist the active run in browser local storage after each turn has fully resolved, and the saved run SHALL be restorable across a page reload, tab close or browser restart. Persistence SHALL NOT change game rules; a restored run SHALL behave as the same run would have without the reload. The saved run SHALL include the freighter parts placed by the player so a restored world keeps them, and every upgrade track including the mining laser level.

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
