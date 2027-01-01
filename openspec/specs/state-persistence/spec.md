# state-persistence Specification

## Purpose

Persists the active run in the browser's local storage so a page reload, tab close, or browser restart can resume it via `CONTINUE` on the title screen.

## Requirements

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

### Requirement: Build mode and placed parts save on placement and turn end
Saving SHALL happen when a freighter part is placed and when a turn ends from the build view, so placements and their scrap cost are not lost across a reload. Build mode itself and the armed part kind SHALL NOT be persisted: a restored run always resumes in the ship view (the spaceship tab active).

#### Scenario: Placement is saved
- **WHEN** the player places a freighter part and then reloads the page
- **THEN** `CONTINUE` restores the run with that part present and the scrap already deducted

#### Scenario: Build mode is not restored
- **WHEN** a run is saved while build mode is active and is later restored
- **THEN** the restored run shows the ship view (spaceship tab active) and not the build view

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

### Requirement: Versioned and tolerant storage
The saved run SHALL be stored under a versioned key in local storage. Missing, unreadable, incompatible-version or malformed saves SHALL be ignored without error, leaving the title screen with `START`, `HOW TO PLAY` and the tutorial toggle only. The stored tutorial preference SHALL be read independently and SHALL NOT affect whether a saved run is accepted.

#### Scenario: No save means no CONTINUE
- **WHEN** the page loads with no saved run
- **THEN** the title screen shows `START`, `HOW TO PLAY` and the tutorial toggle only

#### Scenario: Corrupt save is ignored
- **WHEN** the stored value is malformed or not a valid saved run
- **THEN** the game ignores it and shows the title screen without `CONTINUE`

#### Scenario: Incompatible version is ignored
- **WHEN** the stored value has a different save version
- **THEN** the game ignores it and shows the title screen without `CONTINUE`

#### Scenario: A stored preference does not create CONTINUE
- **WHEN** the page loads with a stored tutorial preference but no saved run
- **THEN** the title screen shows no `CONTINUE` and the tutorial toggle reflects the stored preference

### Requirement: Tutorial preference is persisted
The tutorial preference SHALL be stored in browser local storage under its own key, separate from the saved run, and restored when the page loads. A missing or unreadable preference value SHALL mean the tutorial is enabled. The preference SHALL survive page reloads, run endings, new runs and `START` / `PLAY AGAIN`, and SHALL NOT be cleared when the saved run is cleared.

#### Scenario: Preference defaults to tutorial enabled
- **WHEN** the page loads with no stored tutorial preference, or with an unreadable value
- **THEN** the tutorial preference is enabled and the title screen toggle reads `Tutorial: on`

#### Scenario: Preference survives a reload
- **WHEN** the player turns the tutorial preference off and reloads the page
- **THEN** the preference is still off and the title screen toggle reads `Tutorial: off`

#### Scenario: Preference is independent of the saved run
- **WHEN** the tutorial preference is off and the saved run is cleared (run end, `TITLE` or a new `START`)
- **THEN** the tutorial preference stays off and the next new run skips the tutorial

### Requirement: Skipped tutorial on resumed runs
A saved run SHALL keep its own tutorial state regardless of the tutorial preference. A run saved with a tutorial in progress SHALL resume that tutorial step on `CONTINUE`; a run saved before any turn resolved (seed-only save) SHALL run the tutorial after its starting dialogue only when the tutorial preference is enabled.

#### Scenario: Mid-tutorial save resumes the tutorial step
- **WHEN** a run was saved while its tutorial was in progress and the tutorial preference is disabled, and the player activates `CONTINUE`
- **THEN** the tutorial resumes at the saved step with the same shown controls and queued-scan flags

#### Scenario: Unturned save honors the tutorial preference
- **WHEN** a run was saved before any turn resolved and the player activates `CONTINUE` with the tutorial preference disabled and dismisses the starting dialogue
- **THEN** no tutorial step, cue, highlight or input gating is shown and the run plays normally

#### Scenario: Unturned save runs the tutorial when enabled
- **WHEN** a run was saved before any turn resolved and the player activates `CONTINUE` with the tutorial preference enabled and dismisses the starting dialogue
- **THEN** the tutorial begins at its path step as usual

### Requirement: Escape menu quit keeps the saved run
Quitting to the title screen from the escape menu SHALL keep the saved run: the stored save SHALL NOT be cleared or rewritten by opening the menu, resuming from it or activating `QUIT TO TITLE`. The title screen SHALL therefore offer `CONTINUE` when a saved run exists, resuming the last saved resting state.

#### Scenario: Quit keeps the save and offers CONTINUE
- **WHEN** a run has been saved and the player opens the escape menu and activates `QUIT TO TITLE`
- **THEN** the stored save is unchanged and the title screen shows `CONTINUE`

#### Scenario: CONTINUE after quit resumes the last saved state
- **WHEN** the player activates `CONTINUE` on the title screen after quitting a run from the escape menu
- **THEN** the saved run is restored at the resting point where it was last saved

#### Scenario: Escape menu does not write a save
- **WHEN** the escape menu is opened or resumed from mid-run, before a turn finishes resolving
- **THEN** no saved run is written and the stored save remains the last resting state

### Requirement: Escape menu state is not persisted
The escape menu SHALL NOT be part of the saved run: a run saved while playing is unaffected by opening the menu, and restoring a saved run SHALL always start with the menu closed.

#### Scenario: Restored run has the menu closed
- **WHEN** a run is saved and restored through `CONTINUE`
- **THEN** the restored run shows the playing screen with the escape menu closed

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

### Requirement: Spawned objects survive a reload

The saved run SHALL store the objects spawned on spawner tiles by spawner coordinate and count, so a restored run keeps every spawned object and spawns no duplicates. A save without spawned objects SHALL restore with no spawned objects.

#### Scenario: Spawned objects are saved
- **WHEN** a turn resolves on a manual level with a spawner and the save is written
- **THEN** the stored run includes the number of objects spawned on that spawner coordinate

#### Scenario: Restored run keeps the spawned objects
- **WHEN** a saved run with one object on a spawner is restored through `CONTINUE`
- **THEN** the spawner coordinate holds that one object and no additional object appears without a new tick

#### Scenario: A save predating the spawner restores without objects
- **WHEN** a saved run without a spawned-objects entry is restored
- **THEN** the run has no spawned objects and the run is accepted without error
