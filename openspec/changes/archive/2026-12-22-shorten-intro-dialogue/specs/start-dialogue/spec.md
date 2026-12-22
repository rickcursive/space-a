# Spec Delta

## MODIFIED Requirements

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
