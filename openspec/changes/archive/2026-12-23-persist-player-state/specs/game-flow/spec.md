# Spec Delta

## MODIFIED Requirements

### Requirement: Title screen on load
On page load the game SHALL show a title screen instead of the world. The title screen SHALL display the game title `SPACE-A` and offer a `START` button, a `CONTINUE` button when a saved run exists, and a `HOW TO PLAY` button. No world tile, ship, HUD or ability bar SHALL be interactive while the title screen is shown.

#### Scenario: Load shows the title screen
- **WHEN** the page loads with no saved run
- **THEN** the canvas shows the title screen with the `SPACE-A` title, `START` and `HOW TO PLAY` buttons, and no game run is in progress

#### Scenario: Load with a save offers CONTINUE
- **WHEN** the page loads with a saved run
- **THEN** the title screen shows `START`, `CONTINUE` and `HOW TO PLAY`, and no game run is in progress until `CONTINUE` is activated

#### Scenario: CONTINUE resumes the saved run
- **WHEN** the title screen offers `CONTINUE` and the player activates it
- **THEN** the saved run is restored on its saved screen and gameplay continues from there

#### Scenario: START discards the saved run
- **WHEN** the title screen offers `CONTINUE` and the player activates `START`
- **THEN** the saved run is discarded and a fresh run begins with a newly drawn seed and the starting dialogue

#### Scenario: Game input is ignored on the title screen
- **WHEN** the title screen is shown and the player taps or hovers over the world area or presses a HUD action
- **THEN** no action is queued, no tile is hovered or tapped, and the game state does not change

#### Scenario: Window resize keeps the title screen
- **WHEN** the window is resized while the title screen is shown
- **THEN** the title screen is redrawn at the new logical size and its buttons remain hit-testable

### Requirement: Title returns from the result screen
Activating `TITLE` on the result screen SHALL return to the title screen, ending the run and clearing any saved run.

#### Scenario: Title returns to the start menu
- **WHEN** the player activates `TITLE` on the result screen
- **THEN** the title screen with `START` and `HOW TO PLAY` is shown and no run is in progress

#### Scenario: Title clears the save
- **WHEN** the player activates `TITLE` on the result screen of a run that had been saved
- **THEN** the saved run is removed and the title screen shows no `CONTINUE`

## ADDED Requirements

### Requirement: CONTINUE resumes at the saved screen
`CONTINUE` SHALL restore the saved run exactly at the resting point where it was saved, including a run saved on the station screen. The restored run SHALL remain playable with the same rules as before the reload.

#### Scenario: Saved playing run resumes on the playing screen
- **WHEN** a run was saved while playing and the player activates `CONTINUE`
- **THEN** the playing screen is shown with the ship, resources, fog, turn counter and salvage parts restored

#### Scenario: Saved station run resumes on the station screen
- **WHEN** a run was saved on the station screen and the player activates `CONTINUE`
- **THEN** the station screen is shown with the saved fuel, oxygen, parts and upgrades, and its buttons work

#### Scenario: Saved run resumes the tutorial
- **WHEN** a run was saved mid-tutorial and the player activates `CONTINUE`
- **THEN** the tutorial resumes at the saved step with the same shown controls and queued-scan flags
