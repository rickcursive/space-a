# Spec Delta

## MODIFIED Requirements

### Requirement: Keyboard shortcuts for abilities and submit
While the game is playing and no turn is executing, pressing a digit key `1` to `4` SHALL activate the matching ability slot exactly as clicking that slot does, and pressing `Space` SHALL submit the turn. While the starting dialogue is active, `Space` SHALL act as a dialogue advance. Keyboard shortcuts SHALL be ignored while the title, help, station or result screen is shown, while the escape menu is open, and while a turn is executing.

#### Scenario: Digit key arms the matching slot
- **WHEN** the game is playing and the player presses `1`
- **THEN** the Scan slot is activated and Scan is armed or disarmed as a click would do

#### Scenario: Digit key for an empty slot does nothing
- **WHEN** the game is playing and the player presses `2`
- **THEN** nothing changes

#### Scenario: Space submits the turn
- **WHEN** the game is playing and the player presses `Space`
- **THEN** the turn is submitted through the same path as the Submit button

#### Scenario: Shortcuts are ignored on screens
- **WHEN** the title, help, station or result screen is shown and the player presses `1` to `4` or `Space`
- **THEN** no ability is armed, no turn is submitted and the screen state does not change

#### Scenario: Shortcuts are ignored while the escape menu is open
- **WHEN** the escape menu is open and the player presses a digit key `1` to `4` or `Space`
- **THEN** the armed ability, queue, turn and menu state are unchanged
