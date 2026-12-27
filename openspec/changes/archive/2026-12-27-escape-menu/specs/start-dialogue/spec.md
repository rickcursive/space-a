# Spec Delta

## MODIFIED Requirements

### Requirement: Tap to complete and advance
A tap on the canvas while the dialogue is active SHALL complete the current line instantly if it is still revealing; a tap on a fully revealed line SHALL advance to the next line, or end the dialogue and return to the normal HUD when the last line is dismissed. Pressing `Space` while the dialogue is active SHALL behave as a tap on the canvas. Pressing `Escape` while the dialogue is active SHALL dismiss the whole dialogue box at once, as when its last line is dismissed, leaving the run where it was. A blinking prompt indicator SHALL be shown while a revealed line waits for the next tap.

#### Scenario: Tap during reveal completes the line
- **WHEN** a dialogue line is still revealing and the player taps the canvas
- **THEN** the whole line is shown immediately and the dialogue stays on that line

#### Scenario: Tap on a complete line advances
- **WHEN** a line is fully revealed and the player taps the canvas
- **THEN** the next dialogue line starts revealing from its first character

#### Scenario: Space advances the dialogue
- **WHEN** the dialogue is active and the player presses `Space`
- **THEN** the current line completes if revealing or the dialogue advances to the next line, exactly as a canvas tap would do

#### Scenario: Escape dismisses the dialogue box
- **WHEN** the dialogue is active and the player presses `Escape`
- **THEN** the dialogue box closes completely without advancing line by line, and the same completion effects as dismissing its last line apply

#### Scenario: Final tap closes the dialogue
- **WHEN** the last dialogue line is fully revealed and the player taps the canvas
- **THEN** the dialogue ends and the normal HUD controls become usable

#### Scenario: Blinking prompt marks a waiting line
- **WHEN** a dialogue line is fully revealed and waiting for a tap
- **THEN** a prompt indicator is drawn and blinks over time

### Requirement: Dialogue gates game input
While the dialogue is active, HUD controls, ability slots, keyboard ability shortcuts, tile taps, tile hovers and interactive navigation mode SHALL NOT change the game state; a tap anywhere on the canvas or a `Space` press SHALL only act as dialogue advance, and an `Escape` press SHALL only dismiss the dialogue box. The turn SHALL NOT execute and the world SHALL NOT tick while the dialogue is active.

#### Scenario: HUD buttons are inactive during dialogue
- **WHEN** the dialogue is active and a HUD action or ability shortcut is sent
- **THEN** the queue, armed ability, status and turn remain unchanged

#### Scenario: Interactive mode is off during dialogue
- **WHEN** the dialogue is active
- **THEN** interactive mode is off and the world shows no reachable outline, path arrows or target marker

#### Scenario: World tiles ignore input during dialogue
- **WHEN** the dialogue is active and the player taps or hovers a world tile
- **THEN** no tile is queued or hovered

#### Scenario: Escape only dismisses the dialogue
- **WHEN** the dialogue is active and the player presses `Escape`
- **THEN** the dialogue box closes and the escape menu does not open

#### Scenario: Input works again after the dialogue ends
- **WHEN** the player dismisses the last dialogue line
- **THEN** HUD actions, ability shortcuts, tile taps and tile hovers behave as during normal play, with interactive mode enabled
