# Spec Delta

## REMOVED Requirements

### Requirement: Build mode toggles from the cockpit HUD
**Reason**: The `BUILD` and `EXIT` buttons and the `B` key are replaced by the two cockpit tabs.
**Migration**: Switch cockpit views with the spaceship tab and the wrench tab as defined by `Cockpit tabs switch between the ship view and the build view`.

## ADDED Requirements

### Requirement: Cockpit tabs switch between the ship view and the build view
The cockpit HUD SHALL carry two icon-only tabs on its top edge: a spaceship tab showing the ship view and a wrench tab showing the build view. Activating the wrench tab SHALL enter build mode when the game is playing, no turn is executing, the dialogue is finished, the tutorial is not running and the queue is empty; otherwise it SHALL be dimmed and inert. Activating the spaceship tab SHALL be the only way to leave build mode. No `BUILD`/`EXIT` control or build key SHALL exist.

#### Scenario: Wrench tab enters build mode
- **WHEN** the game is playing, the queue is empty, nothing is executing and the tutorial is not running, and the player activates the wrench tab
- **THEN** the build view is shown in place of the ship view and the ship, queue, resources, turn and world are unchanged

#### Scenario: Spaceship tab leaves build mode
- **WHEN** build mode is active and the player activates the spaceship tab
- **THEN** build mode ends, the ship view is shown again and the ship, resources, turn and placed parts are unchanged

#### Scenario: Wrench tab is dimmed with a queued or executing turn
- **WHEN** the queue holds at least one action, or a turn is executing, and the player activates the wrench tab
- **THEN** build mode is not entered and the game state is unchanged

#### Scenario: Wrench tab is dimmed during dialogue, tutorial and other screens
- **WHEN** the starting dialogue is active, the guided tutorial is running, or a screen other than the playing screen is shown, and the player activates the wrench tab
- **THEN** build mode is not entered and the state does not change

#### Scenario: No build button or build key
- **WHEN** the playing cockpit HUD is drawn
- **THEN** no `BUILD` or `EXIT` control is drawn and pressing `B` does not change the cockpit view

## MODIFIED Requirements

### Requirement: Builder HUD swaps the ability row for the part catalogue
While build mode is active the bottom HUD SHALL keep the fuel, oxygen, scrap and turn row, the two cockpit tabs and the Submit button, and SHALL replace the ability slot row with the part catalogue: one control per freighter part showing its sprite and scrap price, plus a placed counter showing the placements used this turn against the action limit. A control SHALL be disabled when the part's price exceeds the held scrap or the budget is exhausted. There SHALL be no `EXIT` control: the spaceship tab is the only way back to the ship view.

#### Scenario: Builder HUD replaces the ability slots with the catalogue
- **WHEN** build mode is active
- **THEN** the HUD shows the fuel, oxygen, scrap, turn row, the two tabs, the four catalogue controls with sprites and scrap prices, the placed counter and `SUBMIT`, and no ability slot icons or `EXIT` control

#### Scenario: Selecting a catalogue part arms it
- **WHEN** build mode is active, the part is affordable and the budget is not exhausted, and the player taps its catalogue control or presses its digit key
- **THEN** that part kind becomes the armed part kind, its control is highlighted and no tile changes

#### Scenario: Unaffordable or exhausted catalogue part is disabled
- **WHEN** the held scrap is less than a part's price or the per-turn placement budget is exhausted
- **THEN** that catalogue control is drawn disabled and activating it does not arm that part kind
