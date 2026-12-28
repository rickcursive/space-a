## MODIFIED Requirements

### Requirement: Saved run state on reload
The game SHALL persist the active run in browser local storage after each turn has fully resolved, and the saved run SHALL be restorable across a page reload, tab close or browser restart. Persistence SHALL NOT change game rules; a restored run SHALL behave as the same run would have without the reload. The saved run SHALL include the freighter parts placed by the player so a restored world keeps them.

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
- **THEN** ship position and heading, fuel, oxygen, turn counter, scrap, upgrades, known and collected tiles, station hop count, status, and the saved screen and tutorial step are the values the run had when saved

#### Scenario: Placed freighter parts survive a reload
- **WHEN** a saved run with placed freighter parts is restored
- **THEN** every placed part is present at its coordinate with its part kind, and the world tiles, minimap and full map draw them as freighter parts

## ADDED Requirements

### Requirement: Build mode and placed parts save on placement and turn end
Saving SHALL happen when a freighter part is placed and when a turn ends from the builder HUD, so placements and their scrap cost are not lost across a reload. Build mode itself and the armed part kind SHALL NOT be persisted: a restored run always resumes in the cockpit HUD.

#### Scenario: Placement is saved
- **WHEN** the player places a freighter part and then reloads the page
- **THEN** `CONTINUE` restores the run with that part present and the scrap already deducted

#### Scenario: Build mode is not restored
- **WHEN** a run is saved while build mode is active and is later restored
- **THEN** the restored run shows the cockpit HUD and not the builder HUD
