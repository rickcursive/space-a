## MODIFIED Requirements

### Requirement: Tutorial allows only the next action

While a tutorial step is active on the playing screen, only the input that performs the step's next action SHALL be accepted; any other game input (taps on other tiles, other HUD controls, ability keys, submit, undo) SHALL be ignored without changing the game state. On a tile-targeting tutorial step (path, laser target, scan target) a tap on the accepted tile SHALL perform the step's action on the first tap, whether or not any pointer hover preceded it, so touch devices (which have no hover) can complete the step in one tap. A tap on any other tile during those steps SHALL NOT set or move the hovered target and SHALL NOT show a path preview or target marker. Pointer hover outside tile-targeting steps, window resize and frame ticks SHALL continue to work. While a tutorial cue (blink phase or dialogue) is active, game input SHALL be ignored, except that `Escape` dismisses the cue dialogue box and `Space` advances it as before.

#### Scenario: Touch tap commits the guided tile on the first tap
- **WHEN** a path, laser target or scan target step is active and the player taps the highlighted tile on a touch device with no prior hover
- **THEN** the step's action is performed (the move, laser or scan is queued) and the tutorial advances or opens its dialogue as on a mouse click

#### Scenario: Wrong actions are ignored
- **WHEN** a tutorial step is active and the player taps a tile, HUD control or key that is not the step's next action
- **THEN** the queue, armed ability, ship, resources, turn and tutorial step are unchanged

#### Scenario: Off-target taps leave no preview
- **WHEN** a tile-targeting tutorial step is active and the player taps a tile other than the accepted one
- **THEN** the hovered target, path preview, target marker and queue are unchanged

#### Scenario: Hover still works
- **WHEN** a tutorial step is active and the pointer moves over the world
- **THEN** the hovered tile updates as usual

#### Scenario: Frame ticks still advance the tutorial
- **WHEN** a tutorial step is active and frames arrive
- **THEN** the tutorial clock and blink still advance
