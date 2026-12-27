# Spec Delta

## MODIFIED Requirements

### Requirement: Save cleared on run end and title
The saved run SHALL be cleared when a run ends by losing (fuel or oxygen reaches zero away from the station), when the player returns to the title screen from the result screen, and when a new run starts from `START` or `PLAY AGAIN`. A fresh page load SHALL NOT start with the debug overlay saved; the debug overlay setting remains non-persistent.

#### Scenario: Run end clears the save
- **WHEN** a run reaches the result screen (lost with fuel or oxygen at zero)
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
