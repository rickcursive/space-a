# Spec Delta

## MODIFIED Requirements

### Requirement: How-to-play panel
Activating `HOW TO PLAY` on the title screen SHALL show a help panel on the canvas explaining the goal (reach the station to refuel before fuel or oxygen runs out, then keep exploring), the two clocks (oxygen drains on every turn, fuel drains on every move), how to obtain fuel and oxygen (mine ice with the Laser ability; mine debris for scrap), and the basic controls. The panel SHALL show a legend row of the three resource icons with their words (`<fuel icon> FUEL`, `<oxygen icon> OXYGEN`, `<scrap icon> SCRAP`) so the icon vocabulary used in the cockpit and the station screen is taught in words. The panel SHALL explain that the two cockpit tabs on the HUD switch between the ship view and the build view to place freighter parts on known tiles, and SHALL NOT mention a `B` key. The panel SHALL offer a `BACK` control that returns to the title screen and SHALL NOT start a run.

#### Scenario: How to play opens the panel
- **WHEN** the player activates `HOW TO PLAY` on the title screen
- **THEN** a help panel is drawn on the canvas with the goal, the two clocks, how to obtain fuel and oxygen, the controls and the cockpit tabs explanation, and the game is still not in a run

#### Scenario: Help panel shows the resource legend
- **WHEN** the how-to-play panel is shown
- **THEN** it draws the fuel, oxygen and scrap icons each next to its word `FUEL`, `OXYGEN` and `SCRAP`

#### Scenario: Help panel explains the cockpit tabs
- **WHEN** the how-to-play panel is shown
- **THEN** its controls text mentions the cockpit tabs for switching to build mode and contains no `B` key shortcut

#### Scenario: Back returns to the title
- **WHEN** the help panel is shown and the player activates `BACK`
- **THEN** the title screen is shown again and no run has started
