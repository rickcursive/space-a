# Spec Delta

## MODIFIED Requirements

### Requirement: Saved run state on reload
The game SHALL persist the active run in browser local storage after each turn has fully resolved, and the saved run SHALL be restorable across a page reload, tab close or browser restart. Persistence SHALL NOT change game rules; a restored run SHALL behave as the same run would have without the reload.

#### Scenario: A finished turn is saved
- **WHEN** a turn finishes resolving (its last execution phase completes and the run is not lost)
- **THEN** the run's resting state is written to local storage

#### Scenario: Reload does not restart the game
- **WHEN** the player reloads the page after at least one resolved turn
- **THEN** the title screen offers `CONTINUE` and activating it resumes the run at that resting state

#### Scenario: Restored world matches the seed
- **WHEN** a saved run is restored
- **THEN** world tiles, corridor, the station anchor, cleared footprints and station hop count, known and collected tiles, and every mined tile's remaining hit cycles match the run before the reload

#### Scenario: Saved resources and progress are restored
- **WHEN** a saved run is restored
- **THEN** ship position and heading, fuel, oxygen, turn counter, salvage parts, upgrades, known and collected tiles, station hop count, status, and the saved screen and tutorial step are the values the run had when saved
