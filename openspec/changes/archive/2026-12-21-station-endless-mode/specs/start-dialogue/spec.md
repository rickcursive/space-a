# Spec Delta

## MODIFIED Requirements

### Requirement: Starting dialogue opens with every new run
When a run starts (from `START` or `PLAY AGAIN`), a dialogue SHALL be active before the player can act: it SHALL present a short sequence of lines in the bottom HUD container. The sequence SHALL open with a short prologue that wakes the player in their ship (a loud regular noise, a flashing red light, waking in space, a strange signal on the command screen) followed by station-radio lines. The lines SHALL be written in-world and SHALL NOT name HUD controls directly; they SHALL convey that the station is the home base to reach and refuel at before the tanks run out, that salvage pickups can be found and used on the way (and yield salvage parts), and a closing farewell. The dialogue SHALL replay on every new run, including `PLAY AGAIN`.

#### Scenario: Dialogue opens on start
- **WHEN** the player activates `START` and a run begins
- **THEN** the dialogue is active with its first line and the run's HUD controls are not yet usable

#### Scenario: Dialogue replays on play again
- **WHEN** the player activates `PLAY AGAIN` on the result screen
- **THEN** a new run begins and the starting dialogue is active again from its first line

#### Scenario: Dialogue content stays in-world and states the goal
- **WHEN** the player reads through all dialogue lines
- **THEN** the lines open with a prologue that wakes the player in space and then station-radio messages that mention reaching the station to refuel, tanks running out, lost supplies to pick up (and salvage parts), and a farewell, and do not name HUD controls such as queue or submit

#### Scenario: Dialogue is not shown on the title or help screens
- **WHEN** the title screen or the how-to-play panel is shown
- **THEN** no starting dialogue is active
