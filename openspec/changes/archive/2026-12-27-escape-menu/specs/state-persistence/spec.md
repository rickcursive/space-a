# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Save cleared on run end and title
The saved run SHALL be cleared when a run ends by losing (fuel or oxygen reaches zero away from the station), when the player returns to the title screen from the result screen, and when a new run starts from `START` or `PLAY AGAIN`. Quitting to the title screen from the escape menu SHALL NOT clear the saved run. A fresh page load SHALL NOT start with the debug overlay saved; the debug overlay setting remains non-persistent.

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
- **THEN** any older save is discarded and the new run becomes the saved run

#### Scenario: Debug overlay is not restored
- **WHEN** a saved run is restored after the debug overlay was enabled before the reload
- **THEN** the debug overlay starts disabled again
