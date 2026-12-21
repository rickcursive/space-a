# Spec Delta

## MODIFIED Requirements

### Requirement: How-to-play panel
Activating `HOW TO PLAY` on the title screen SHALL show a help panel on the canvas explaining the goal (dock at the station before fuel or oxygen runs out) and the basic controls (tap tiles to navigate and build a path, use the ability bar and keys `1`-`4` for abilities, and submit the turn with the red button or `Space`). The panel SHALL offer a `BACK` control that returns to the title screen and SHALL NOT start a run.

#### Scenario: How to play opens the panel
- **WHEN** the player activates `HOW TO PLAY` on the title screen
- **THEN** a help panel is drawn on the canvas with the goal and controls, and the game is still not in a run

#### Scenario: Back returns to the title
- **WHEN** the help panel is shown and the player activates `BACK`
- **THEN** the title screen is shown again and no run has started
