# Spec Delta

## REMOVED Requirements

### Requirement: Result screen when a run ends
When a run's turn resolution ends in `Won` or `Lost`, the game SHALL enter the result screen. The frozen world SHALL remain drawn behind a dim overlay and a centered panel SHALL show the outcome (`DOCKED` or `GAME OVER`) and the turns taken, with `PLAY AGAIN` and `TITLE` buttons. Game input SHALL be ignored while the result screen is shown, except for those two buttons.

**Reason**: The run no longer has a `Won` outcome (`DOCKED` is gone); runs end by loss (`GAME OVER`) or by `END RUN` from the station screen (`RUN ENDED`), and the result panel also shows the salvage parts held.

**Migration**: See the added `Result screen on run end` requirement in this delta: the same screen, with outcomes `GAME OVER` (lost) and `RUN ENDED` (voluntary end from the station), turns taken and salvage parts held.

## ADDED Requirements

### Requirement: Result screen on run end
When a run ends — lost (fuel or oxygen reaches zero away from the station) or ended voluntarily from the station screen — the game SHALL enter the result screen. The frozen world SHALL remain drawn behind a dim overlay and a centered panel SHALL show the outcome (`GAME OVER` when lost, `RUN ENDED` when ended voluntarily), the turns taken and the salvage parts held, with `PLAY AGAIN` and `TITLE` buttons. Game input SHALL be ignored while the result screen is shown, except for those two buttons.

#### Scenario: Loss shows the GAME OVER result
- **WHEN** a turn resolves with fuel or oxygen at zero away from the station
- **THEN** the result screen is shown with `GAME OVER`, the turns taken, the salvage parts held, and `PLAY AGAIN` and `TITLE` buttons

#### Scenario: Voluntary end shows the RUN ENDED result
- **WHEN** the player activates `END RUN` on the station screen
- **THEN** the result screen is shown with `RUN ENDED`, the turns taken, the salvage parts held, and `PLAY AGAIN` and `TITLE` buttons

#### Scenario: World input is ignored on the result screen
- **WHEN** the result screen is shown and the player taps or hovers a world tile or presses a HUD action
- **THEN** the run state does not change

#### Scenario: Result appears after the turn finishes resolving
- **WHEN** the final turn's execution animation is still playing
- **THEN** the result screen is not shown until the turn finishes resolving

## MODIFIED Requirements

### Requirement: How-to-play panel
Activating `HOW TO PLAY` on the title screen SHALL show a help panel on the canvas explaining the goal (reach the station to refuel before fuel or oxygen runs out, then keep exploring) and the basic controls (queue up to four actions, tap tiles to navigate, submit the turn). The panel SHALL offer a `BACK` control that returns to the title screen and SHALL NOT start a run.

#### Scenario: How to play opens the panel
- **WHEN** the player activates `HOW TO PLAY` on the title screen
- **THEN** a help panel is drawn on the canvas with the goal and controls, and the game is still not in a run

#### Scenario: Back returns to the title
- **WHEN** the help panel is shown and the player activates `BACK`
- **THEN** the title screen is shown again and no run has started
