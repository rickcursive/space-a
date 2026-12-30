# Spec Delta

## MODIFIED Requirements

### Requirement: Title screen on load
On page load the game SHALL show a title screen instead of the world. The title screen SHALL display the game title `SPACE-A` and offer a `START` button, a `CONTINUE` button when a saved run exists, a `HOW TO PLAY` button, a `LEVELS` button, a `LEVEL EDITOR` button, and a tutorial toggle button whose label shows the current tutorial preference (`Tutorial: on` or `Tutorial: off`). No world tile, ship, HUD or ability bar SHALL be interactive while the title screen is shown.

#### Scenario: Load shows the title screen
- **WHEN** the page loads with no saved run
- **THEN** the canvas shows the title screen with the `SPACE-A` title, `START`, `HOW TO PLAY`, `LEVELS`, `LEVEL EDITOR` and the tutorial toggle button, and no game run is in progress

#### Scenario: Load with a save offers CONTINUE
- **WHEN** the page loads with a saved run
- **THEN** the title screen shows `START`, `CONTINUE`, `HOW TO PLAY`, `LEVELS`, `LEVEL EDITOR` and the tutorial toggle button, and no game run is in progress until `CONTINUE` is activated

#### Scenario: Tutorial toggle reflects the preference
- **WHEN** the title screen is shown
- **THEN** its tutorial toggle button reads `Tutorial: on` when the tutorial preference is enabled and `Tutorial: off` when it is disabled

#### Scenario: Activating the tutorial toggle flips the preference
- **WHEN** the player activates the tutorial toggle button on the title screen
- **THEN** the tutorial preference flips and the button label updates to the new state, without starting a run or changing the saved run

#### Scenario: CONTINUE resumes the saved run
- **WHEN** the title screen offers `CONTINUE` and the player activates it
- **THEN** the saved run is restored on its saved screen and gameplay continues from there

#### Scenario: START discards the saved run
- **WHEN** the title screen offers `CONTINUE` and the player activates `START`
- **THEN** the saved run is discarded and a fresh run begins with a newly drawn seed and the starting dialogue

#### Scenario: LEVELS opens the level list
- **WHEN** the title screen is shown and the player activates `LEVELS`
- **THEN** the `LEVELS` screen listing the manual levels is shown and no run is in progress

#### Scenario: A manual level save does not add title CONTINUE
- **WHEN** the page loads with only a saved manual-level run and no seeded save
- **THEN** the title screen shows no `CONTINUE`, and the saved run is offered as CONTINUE on its `LEVELS` row

#### Scenario: LEVEL EDITOR opens the editor
- **WHEN** the title screen is shown and the player activates `LEVEL EDITOR`
- **THEN** the level editor screen is shown and no run is in progress

#### Scenario: Game input is ignored on the title screen
- **WHEN** the title screen is shown and the player taps or hovers over the world area or presses a HUD action
- **THEN** no action is queued, no tile is hovered or tapped, and the game state does not change

#### Scenario: Window resize keeps the title screen
- **WHEN** the window is resized while the title screen is shown
- **THEN** the title screen is redrawn at the new logical size and its buttons remain hit-testable
