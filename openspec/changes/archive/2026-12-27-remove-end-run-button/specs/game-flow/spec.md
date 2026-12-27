# Spec Delta

## REMOVED Requirements

### Requirement: Result screen on run end
When a run ends — lost (fuel or oxygen reaches zero away from the station) or ended voluntarily from the station screen — the game SHALL enter the result screen. The frozen world SHALL remain drawn behind a dim overlay and a centered panel SHALL show the outcome (`GAME OVER` when lost, `RUN ENDED` when ended voluntarily), the turns taken and the salvage parts held, with `PLAY AGAIN` and `TITLE` buttons. Game input SHALL be ignored while the result screen is shown, except for those two buttons. A tutorial highlight or cue SHALL NOT be shown on top of the result screen.

**Reason**: The station screen no longer offers `END RUN`, so a run can no longer be ended voluntarily and the `RUN ENDED` outcome is removed. Runs now end only by loss, always shown as `GAME OVER`.

**Migration**: Replaced by the `Result screen on a lost run` requirement below: same result screen, turns taken, salvage parts held and `PLAY AGAIN` / `TITLE` buttons, with `GAME OVER` as the only outcome.

## ADDED Requirements

### Requirement: Result screen on a lost run
When a run is lost (fuel or oxygen reaches zero away from the station), the game SHALL enter the result screen. The frozen world SHALL remain drawn behind a dim overlay and a centered panel SHALL show `GAME OVER`, the turns taken and the salvage parts held, with `PLAY AGAIN` and `TITLE` buttons. Game input SHALL be ignored except for those two buttons, and no tutorial highlight or cue SHALL be drawn. No screen SHALL offer a way to end a run voluntarily.

#### Scenario: Loss shows the GAME OVER result
- **WHEN** a turn resolves with fuel or oxygen at zero away from the station
- **THEN** the result screen is shown with `GAME OVER`, the turns taken, the salvage parts held, and `PLAY AGAIN` and `TITLE` buttons

#### Scenario: World input is ignored on the result screen
- **WHEN** the result screen is shown and the player taps or hovers a world tile or presses a HUD action
- **THEN** the run state does not change

#### Scenario: Result appears after the turn finishes resolving
- **WHEN** the final turn's execution animation is still playing
- **THEN** the result screen is not shown until the turn finishes resolving

#### Scenario: Result screen wins over the tutorial
- **WHEN** a run ends while the tutorial is still active
- **THEN** the result screen is shown without any tutorial overlay or cue
