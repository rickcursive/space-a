# Spec Delta

## MODIFIED Requirements

### Requirement: How-to-play panel
Activating `HOW TO PLAY` on the title screen SHALL show a help panel on the canvas explaining the goal (reach the station to refuel before fuel or oxygen runs out, then keep exploring), the two clocks (oxygen drains on every turn, fuel drains on every move), how to obtain fuel and oxygen (mine ice with the Laser ability; mine debris for salvage parts), and the basic controls. The panel SHALL offer a `BACK` control that returns to the title screen and SHALL NOT start a run.

#### Scenario: How to play opens the panel
- **WHEN** the player activates `HOW TO PLAY` on the title screen
- **THEN** a help panel is drawn on the canvas with the goal, the two clocks, how to obtain fuel and oxygen, and the controls, and the game is still not in a run

#### Scenario: Back returns to the title
- **WHEN** the help panel is shown and the player activates `BACK`
- **THEN** the title screen is shown again and no run has started
