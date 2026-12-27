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
- **THEN** world tiles, corridor, the station anchor, cleared footprints and station hop count, and known/collected tiles match the run before the reload

#### Scenario: Saved resources and progress are restored
- **WHEN** a saved run is restored
- **THEN** ship position and heading, fuel, oxygen, turn counter, salvage parts, upgrades, known and collected tiles, station hop count, status, and the saved screen and tutorial step are the values the run had when saved

### Requirement: Save points
The game SHALL save only stable run state: not while a turn is executing, not the transient animation or input state, and not during the intro dialogue before the first turn resolves. Mid-turn reloads therefore resume at the previous saved resting state.

#### Scenario: Mid-turn reload resumes the prior state
- **WHEN** the page is reloaded while a turn's execution is still animating
- **THEN** `CONTINUE` restores the state saved after the previous resolved turn (or the unturned run seed), not a half-executed turn

#### Scenario: Station actions are saved
- **WHEN** the player activates `REFUEL`, buys an upgrade, or activates `UNDOCK` on the station screen
- **THEN** the updated run state is written to local storage

#### Scenario: Station glide is saved when undock completes
- **WHEN** the player activates `UNDOCK` to start the station glide
- **THEN** the moved station anchor, cleared footprint and updated hop count are written to local storage when the undock completes, without waiting for the visual glide animation

#### Scenario: Unturned run saves only its seed
- **WHEN** a new run is started and no turn has resolved yet
- **THEN** only the run's seed is saved, and `CONTINUE` restarts the run from that seed with the intro dialogue and tutorial

#### Scenario: Save payload excludes transient state
- **WHEN** the run state is serialized
- **THEN** the in-flight execution, queued actions, armed ability, hovered tile, dialogue, camera and frame clocks are not included
