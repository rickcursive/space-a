# Spec Delta

## ADDED Requirements

### Requirement: Escape menu on the playing screen
While the game is on the playing screen, pressing `Escape` SHALL open an escape menu overlay drawn on the canvas over the frozen world: a centered panel titled `MENU` with `RESUME` and `QUIT TO TITLE` buttons. Opening the menu SHALL NOT change the ship, queue, armed ability, resources, turn, visibility, tutorial step or saved run. While the menu is open, only `RESUME`, `QUIT TO TITLE`, a pan or another `Escape` SHALL be accepted; tile taps, hover, HUD controls, ability keys, `Space`, `M` and the minimap SHALL be ignored. `RESUME` (or pressing `Escape` again) SHALL close the menu and return to the run exactly where it was. The menu SHALL NOT be open on any other screen.

#### Scenario: Escape opens the menu
- **WHEN** the game is playing with no overlay open and the player presses `Escape`
- **THEN** the escape menu is shown with the `MENU` title and `RESUME` and `QUIT TO TITLE` buttons

#### Scenario: Resume closes the menu
- **WHEN** the escape menu is open and the player activates `RESUME` or presses `Escape`
- **THEN** the menu closes and the run continues with the same ship, queue, resources, turn, armed ability and tutorial step

#### Scenario: Game input is ignored while the menu is open
- **WHEN** the escape menu is open and the player taps a world tile, presses an ability digit key, `Space` or `M`, or activates a HUD control
- **THEN** nothing changes and the menu stays open

#### Scenario: The menu is not available on other screens
- **WHEN** the title, help, station or result screen is shown and the player presses `Escape`
- **THEN** no menu opens and the screen state does not change

### Requirement: Escape menu quit returns to the title
Activating `QUIT TO TITLE` on the escape menu SHALL leave the run and show the title screen (`START`, `HOW TO PLAY` and the tutorial toggle, plus `CONTINUE` when a saved run exists), closing the menu and any open map and ending any tutorial. The saved run SHALL be kept unchanged: nothing is cleared or written to storage on quit, so `CONTINUE` resumes the last saved state.

#### Scenario: Quit to title ends the run view
- **WHEN** the escape menu is open and the player activates `QUIT TO TITLE`
- **THEN** the title screen is shown, the menu is closed and no tutorial highlight is shown

#### Scenario: Quit keeps the saved run
- **WHEN** a run has been saved and the player opens the escape menu and activates `QUIT TO TITLE`
- **THEN** the stored save is unchanged and the title screen offers `CONTINUE`, which resumes the saved run

### Requirement: Escape precedence on the playing screen
On the playing screen, `Escape` SHALL resolve in this order: during a turn or station glide execution it SHALL be ignored (no menu, no dialogue dismissal, no title); otherwise it closes an open escape menu; otherwise it closes an open full map; otherwise it dismisses a showing dialogue box entirely (all lines) as dismissing its last line would; otherwise, while a tutorial cue blink is active with no dialogue box, it SHALL be ignored; otherwise it SHALL open the escape menu. `Escape` SHALL leave the game state unchanged apart from those actions.

#### Scenario: Escape is ignored during execution
- **WHEN** a turn or station glide is executing and the player presses `Escape`
- **THEN** no menu opens, no dialogue is dismissed and the screen and run state are unchanged

#### Scenario: Escape closes an open map before opening the menu
- **WHEN** the full map is open and the player presses `Escape`
- **THEN** the map closes and the escape menu is not opened

#### Scenario: Escape dismisses a dialogue box
- **WHEN** a starting dialogue or tutorial cue dialogue box is showing and no menu or map is open and the player presses `Escape`
- **THEN** the dialogue box closes completely and its completion effects apply exactly as when its last line is dismissed

#### Scenario: Escape during a tutorial cue blink does nothing
- **WHEN** a tutorial cue is blinking with no dialogue box yet and the player presses `Escape`
- **THEN** nothing changes and the cue keeps running

## MODIFIED Requirements

### Requirement: Result screen on a lost run
When a run is lost (fuel or oxygen reaches zero away from the station), the game SHALL enter the result screen. The frozen world SHALL remain drawn behind a dim overlay and a centered panel SHALL show `GAME OVER`, the turns taken and the salvage parts held, with `PLAY AGAIN` and `TITLE` buttons. Game input SHALL be ignored except for those two buttons, and no tutorial highlight or cue SHALL be drawn. No screen SHALL offer a way to end a run voluntarily except the escape menu's `QUIT TO TITLE`.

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
