# Spec Delta

## MODIFIED Requirements

### Requirement: Start begins a run with a fresh random seed
Activating `START` on the title screen SHALL begin a new run on a fresh world seed drawn at random from the browser, leaving the title screen for the playing screen. Each new run (first start, play again) SHALL draw a new seed so maps differ between runs. World generation SHALL remain a pure function of the seed. The new run SHALL open with the starting dialogue active before the HUD controls become usable, and SHALL run the guided tutorial once the dialogue is dismissed.

#### Scenario: Start begins playing
- **WHEN** the player activates `START` on the title screen
- **THEN** the game enters the playing screen with the ship at the start tile, the starting fuel and oxygen, turn 0, an empty queue, status playing, and the starting dialogue active

#### Scenario: Start draws a fresh seed
- **WHEN** a run is started
- **THEN** the run uses a seed obtained from the browser's random source rather than a fixed constant

#### Scenario: Consecutive runs may differ
- **WHEN** the player starts a run, finishes it, and plays again
- **THEN** the second run is generated from a newly drawn seed, so its map may differ from the first

#### Scenario: Same seed reproduces the same world
- **WHEN** two runs are initialised with the same seed
- **THEN** both generate identical tile content at every coordinate

### Requirement: Play again starts a new run
Activating `PLAY AGAIN` on the result screen SHALL start a new run with a freshly drawn random seed, as if `START` had been pressed: starting resources, turn 0, empty queue, and status playing, with the starting dialogue active again before the HUD controls become usable, followed by the guided tutorial once the dialogue is dismissed.

#### Scenario: Play again resets the run
- **WHEN** the player activates `PLAY AGAIN` on the result screen
- **THEN** a new run begins on the playing screen with starting fuel and oxygen, turn 0, an empty queue, no known tiles beyond the start and station, status playing, and the starting dialogue active

#### Scenario: Play again uses a new seed
- **WHEN** the player activates `PLAY AGAIN`
- **THEN** the new run uses a newly drawn seed rather than the finished run's seed

### Requirement: Result screen on run end
When a run ends — lost (fuel or oxygen reaches zero away from the station) or ended voluntarily from the station screen — the game SHALL enter the result screen. The frozen world SHALL remain drawn behind a dim overlay and a centered panel SHALL show the outcome (`GAME OVER` when lost, `RUN ENDED` when ended voluntarily), the turns taken and the salvage parts held, with `PLAY AGAIN` and `TITLE` buttons. Game input SHALL be ignored while the result screen is shown, except for those two buttons. A tutorial highlight or cue SHALL NOT be shown on top of the result screen.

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

#### Scenario: Result screen wins over the tutorial
- **WHEN** a run ends while the tutorial is still active
- **THEN** the result screen is shown without any tutorial overlay or cue
