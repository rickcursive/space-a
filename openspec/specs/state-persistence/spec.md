# state-persistence Specification

## Purpose

Persists the active run in the browser's local storage so a page reload, tab close, or browser restart can resume it via `CONTINUE` on the title screen.

## Requirements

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
- **THEN** world tiles, corridor, the station anchor and cleared footprint, and known/collected tiles match the run before the reload

#### Scenario: Saved resources and progress are restored
- **WHEN** a saved run is restored
- **THEN** ship position and heading, fuel, oxygen, turn counter, salvage parts, upgrades, known and collected tiles, status, and the saved screen and tutorial step are the values the run had when saved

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
- **THEN** the moved station anchor and cleared footprint are written to local storage when the undock completes, without waiting for the visual glide animation

#### Scenario: Unturned run saves only its seed
- **WHEN** a new run is started and no turn has resolved yet
- **THEN** only the run's seed is saved, and `CONTINUE` restarts the run from that seed with the intro dialogue and tutorial

#### Scenario: Save payload excludes transient state
- **WHEN** the run state is serialized
- **THEN** the in-flight execution, queued actions, armed ability, hovered tile, dialogue, camera and frame clocks are not included

### Requirement: Versioned and tolerant storage
The saved run SHALL be stored under a versioned key in local storage. Missing, unreadable, incompatible-version or malformed saves SHALL be ignored without error, leaving the title screen with `START` and `HOW TO PLAY` only.

#### Scenario: No save means no CONTINUE
- **WHEN** the page loads with no saved run
- **THEN** the title screen shows `START` and `HOW TO PLAY` only

#### Scenario: Corrupt save is ignored
- **WHEN** the stored value is malformed or not a valid saved run
- **THEN** the game ignores it and shows the title screen without `CONTINUE`

#### Scenario: Incompatible version is ignored
- **WHEN** the stored value has a different save version
- **THEN** the game ignores it and shows the title screen without `CONTINUE`

### Requirement: Save cleared on run end and title
The saved run SHALL be cleared when a run ends (lost or ended voluntarily from the station), when the player returns to the title screen from the result screen, and when a new run starts from `START` or `PLAY AGAIN`. A fresh page load SHALL NOT start with the debug overlay saved; the debug overlay setting remains non-persistent.

#### Scenario: Run end clears the save
- **WHEN** a run reaches the result screen (lost with fuel or oxygen at zero, or ended from the station)
- **THEN** the saved run is removed and the title screen shows no `CONTINUE`

#### Scenario: TITLE clears the save
- **WHEN** the player activates `TITLE` on the result screen
- **THEN** the saved run is removed

#### Scenario: New run replaces the save
- **WHEN** the player activates `START` or `PLAY AGAIN`
- **THEN** any older save is discarded and the new run becomes the saved run

#### Scenario: Debug overlay is not restored
- **WHEN** a saved run is restored after the debug overlay was enabled before the reload
- **THEN** the debug overlay starts disabled again
