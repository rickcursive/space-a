# Spec Delta

## ADDED Requirements

### Requirement: Escape menu during the tutorial
During tutorial steps, the escape menu SHALL be available as on any other playing-screen moment: pressing `Escape` with no map, dialogue, cue blink or execution active SHALL open the escape menu without changing the tutorial step, revealed cockpit controls, queue or cue, and `RESUME` SHALL return to the same tutorial view. While a tutorial cue dialogue is showing, `Escape` SHALL dismiss the dialogue box completely in the same way as dismissing its last line; while a tutorial cue is blinking with no dialogue box, `Escape` SHALL be ignored. Return to the title from the escape menu SHALL end the tutorial.

#### Scenario: Escape opens the menu during a tutorial step
- **WHEN** a tutorial step is active and the player presses `Escape`
- **THEN** the escape menu opens and the tutorial step, queue, cue and shown cockpit controls are unchanged

#### Scenario: Resume returns to the tutorial
- **WHEN** the escape menu is open during a tutorial step and the player activates `RESUME`
- **THEN** the menu closes and the same tutorial step is shown with the same highlight

#### Scenario: Escape dismisses a tutorial cue dialogue
- **WHEN** a tutorial cue dialogue box is showing and the player presses `Escape`
- **THEN** the dialogue box closes completely and the tutorial continues as after its last line is dismissed

#### Scenario: Escape is ignored during a cue blink
- **WHEN** a tutorial cue is blinking with no dialogue box yet and the player presses `Escape`
- **THEN** the cue keeps blinking and no escape menu opens

## MODIFIED Requirements

### Requirement: Tutorial allows only the next action
While a tutorial step is active on the playing screen, only the input that performs the step's next action SHALL be accepted; any other game input (taps on other tiles, other HUD controls, ability keys, submit, undo) SHALL be ignored without changing the game state. Pointer hover, window resize and frame ticks SHALL continue to work. While a tutorial cue (blink phase or dialogue) is active, game input SHALL be ignored, except that `Escape` dismisses the cue dialogue box and `Space` advances it as before.

#### Scenario: Wrong actions are ignored
- **WHEN** a tutorial step is active and the player taps a tile, HUD control or key that is not the step's next action
- **THEN** the queue, armed ability, ship, resources, turn and tutorial step are unchanged

#### Scenario: Hover still works
- **WHEN** a tutorial step is active and the pointer moves over the world
- **THEN** the hovered tile updates as usual

#### Scenario: Frame ticks still advance the tutorial
- **WHEN** a tutorial step is active and frames arrive
- **THEN** the tutorial clock and blink still advance
