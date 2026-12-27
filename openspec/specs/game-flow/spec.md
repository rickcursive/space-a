# game-flow Specification

## Purpose

Defines the run lifecycle on the canvas: the title screen and its menu, the how-to-play panel, starting a run with a fresh random seed, and the end-of-run result screen that loops back into a new run or the title.

## Requirements

### Requirement: Title screen on load
On page load the game SHALL show a title screen instead of the world. The title screen SHALL display the game title `SPACE-A` and offer a `START` button, a `CONTINUE` button when a saved run exists, a `HOW TO PLAY` button, and a tutorial toggle button whose label shows the current tutorial preference (`Tutorial: on` or `Tutorial: off`). No world tile, ship, HUD or ability bar SHALL be interactive while the title screen is shown.

#### Scenario: Load shows the title screen
- **WHEN** the page loads with no saved run
- **THEN** the canvas shows the title screen with the `SPACE-A` title, `START`, `HOW TO PLAY` and the tutorial toggle button, and no game run is in progress

#### Scenario: Load with a save offers CONTINUE
- **WHEN** the page loads with a saved run
- **THEN** the title screen shows `START`, `CONTINUE`, `HOW TO PLAY` and the tutorial toggle button, and no game run is in progress until `CONTINUE` is activated

#### Scenario: Tutorial toggle reflects the preference
- **WHEN** the title screen is shown
- **THEN** its tutorial toggle button reads `Tutorial: on` when the tutorial preference is enabled and `Tutorial: off` when it is disabled

#### Scenario: Activating the tutorial toggle flips the preference
- **WHEN** the player activates the tutorial toggle button on the title screen
- **THEN** the tutorial preference flips and the button label updates to the new state, without starting a run or changing the saved run

#### Scenario: CONTINUE resumes the saved run
- **WHEN** the title screen offers `CONTINUE` and the player activates it
- **THEN** the saved run is restored on its saved screen and gameplay continues from there

#### Scenario: START discards the saved run
- **WHEN** the title screen offers `CONTINUE` and the player activates `START`
- **THEN** the saved run is discarded and a fresh run begins with a newly drawn seed and the starting dialogue

#### Scenario: Game input is ignored on the title screen
- **WHEN** the title screen is shown and the player taps or hovers over the world area or presses a HUD action
- **THEN** no action is queued, no tile is hovered or tapped, and the game state does not change

#### Scenario: Window resize keeps the title screen
- **WHEN** the window is resized while the title screen is shown
- **THEN** the title screen is redrawn at the new logical size and its buttons remain hit-testable

### Requirement: Start begins a run with a fresh random seed
Activating `START` on the title screen SHALL begin a new run on a fresh world seed drawn at random from the browser, leaving the title screen for the playing screen. Each new run (first start, play again) SHALL draw a new seed so maps differ between runs. World generation SHALL remain a pure function of the seed. The new run SHALL open with the starting dialogue active before the HUD controls become usable; once the dialogue is dismissed the guided tutorial SHALL run when the tutorial preference is enabled and SHALL NOT run when it is disabled.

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

#### Scenario: Start runs the tutorial when it is enabled
- **WHEN** the tutorial preference is enabled and the player dismisses the starting dialogue of a run started from `START`
- **THEN** the guided tutorial begins at its path step as before

#### Scenario: Start skips the tutorial when it is disabled
- **WHEN** the tutorial preference is disabled and the player dismisses the starting dialogue of a run started from `START`
- **THEN** the starting dialogue still plays and is dismissed the same way, and afterwards the playing screen shows the full cockpit with no tutorial step, cue, highlight or input gating

### Requirement: How-to-play panel
Activating `HOW TO PLAY` on the title screen SHALL show a help panel on the canvas explaining the goal (reach the station to refuel before fuel or oxygen runs out, then keep exploring), the two clocks (oxygen drains on every turn, fuel drains on every move), how to obtain fuel and oxygen (mine ice with the Laser ability; mine debris for scrap), and the basic controls. The panel SHALL offer a `BACK` control that returns to the title screen and SHALL NOT start a run.

#### Scenario: How to play opens the panel
- **WHEN** the player activates `HOW TO PLAY` on the title screen
- **THEN** a help panel is drawn on the canvas with the goal, the two clocks, how to obtain fuel and oxygen, and the controls, and the game is still not in a run

#### Scenario: Back returns to the title
- **WHEN** the help panel is shown and the player activates `BACK`
- **THEN** the title screen is shown again and no run has started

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

### Requirement: Play again starts a new run
Activating `PLAY AGAIN` on the result screen SHALL start a new run with a freshly drawn random seed, as if `START` had been pressed: starting resources, turn 0, empty queue, and status playing, with the starting dialogue active again before the HUD controls become usable, followed by the guided tutorial once the dialogue is dismissed when the tutorial preference is enabled.

#### Scenario: Play again resets the run
- **WHEN** the player activates `PLAY AGAIN` on the result screen
- **THEN** a new run begins on the playing screen with starting fuel and oxygen, turn 0, an empty queue, no known tiles beyond the start and station, status playing, and the starting dialogue active

#### Scenario: Play again uses a new seed
- **WHEN** the player activates `PLAY AGAIN`
- **THEN** the new run uses a newly drawn seed rather than the finished run's seed

#### Scenario: Play again honors the tutorial preference
- **WHEN** the tutorial preference is disabled and the player activates `PLAY AGAIN` and dismisses the starting dialogue
- **THEN** the new run shows the full cockpit with no tutorial step, cue, highlight or input gating

### Requirement: Title returns from the result screen
Activating `TITLE` on the result screen SHALL return to the title screen, ending the run and clearing any saved run.

#### Scenario: Title returns to the start menu
- **WHEN** the player activates `TITLE` on the result screen
- **THEN** the title screen with `START` and `HOW TO PLAY` is shown and no run is in progress

#### Scenario: Title clears the save
- **WHEN** the player activates `TITLE` on the result screen of a run that had been saved
- **THEN** the saved run is removed and the title screen shows no `CONTINUE`

### Requirement: CONTINUE resumes at the saved screen
`CONTINUE` SHALL restore the saved run exactly at the resting point where it was saved, including a run saved on the station screen. The restored run SHALL remain playable with the same rules as before the reload.

#### Scenario: Saved playing run resumes on the playing screen
- **WHEN** a run was saved while playing and the player activates `CONTINUE`
- **THEN** the playing screen is shown with the ship, resources, fog, turn counter and salvage parts restored

#### Scenario: Saved station run resumes on the station screen
- **WHEN** a run was saved on the station screen and the player activates `CONTINUE`
- **THEN** the station screen is shown with the saved fuel, oxygen, parts and upgrades, and its buttons work

#### Scenario: Saved run resumes the tutorial
- **WHEN** a run was saved mid-tutorial and the player activates `CONTINUE`
- **THEN** the tutorial resumes at the saved step with the same shown controls and queued-scan flags
