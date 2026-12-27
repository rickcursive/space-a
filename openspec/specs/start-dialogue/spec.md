# start-dialogue Specification

## Purpose

Defines the starting dialogue that plays inside the bottom HUD container at the start of every run: its station-radio content, Game Boy style typewriter reveal, tap-to-advance flow and input gating until the player dismisses it.

## Requirements

### Requirement: Starting dialogue opens with every new run
When a run starts (from `START` or `PLAY AGAIN`), a dialogue SHALL be active before the player can act: it SHALL present a short sequence of lines in the bottom HUD container. The sequence SHALL consist of exactly two lines: `YOU WAKE UP IN SPACE`, followed by `DOCK AT THE SPACE STATION`. The lines SHALL be written in-world and SHALL NOT name HUD controls directly. The dialogue SHALL replay on every new run, including `PLAY AGAIN`.

#### Scenario: Dialogue opens on start
- **WHEN** the player activates `START` and a run begins
- **THEN** the dialogue is active with its first line and the run's HUD controls are not yet usable

#### Scenario: Dialogue replays on play again
- **WHEN** the player activates `PLAY AGAIN` on the result screen
- **THEN** a new run begins and the starting dialogue is active again from its first line

#### Scenario: Dialogue content stays in-world and states the goal
- **WHEN** the player reads through all dialogue lines
- **THEN** the lines are exactly `YOU WAKE UP IN SPACE` then `DOCK AT THE SPACE STATION`, and do not name HUD controls such as queue or submit

#### Scenario: Dialogue is not shown on the title or help screens
- **WHEN** the title screen or the how-to-play panel is shown
- **THEN** no starting dialogue is active

### Requirement: Typewriter letter reveal
Each dialogue line SHALL reveal its letters one at a time with a Game Boy style typewriter animation driven by the frame clock, so the line is fully shown after a bounded time without further input. The dialogue SHALL report itself as animating while any letters are still being revealed so the canvas keeps receiving frames.

#### Scenario: Letters appear progressively
- **WHEN** a dialogue line begins revealing and frames advance
- **THEN** the number of visible characters grows over time until the whole line is shown

#### Scenario: Reveal finishes without input
- **WHEN** no tap occurs while a line is revealing
- **THEN** the line reaches its full text and the reveal stops advancing

#### Scenario: Frames keep running during reveal
- **WHEN** a dialogue line is still revealing
- **THEN** the game is considered animating so the browser keeps delivering frames

#### Scenario: Reveal timing is deterministic
- **WHEN** the same elapsed frame time is applied to the same dialogue state
- **THEN** the same number of characters is revealed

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
