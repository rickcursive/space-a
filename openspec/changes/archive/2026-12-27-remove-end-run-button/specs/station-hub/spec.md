# Spec Delta

## MODIFIED Requirements

### Requirement: Station screen on docking
When a turn's execution moves the ship from a non-station tile onto any tile of the station footprint and the run is not lost, the game SHALL stop the queue at that move, run one tick and show the station screen over the frozen world with the title `STATION`, a compact stat strip (turns, salvage parts, fuel and oxygen against their current maxima), four upgrade rows, and the buttons `REFUEL` and `UNDOCK`. Game input SHALL be ignored while it is shown except for those buttons and the upgrade buy buttons. This docking rule SHALL hold for both the instantaneous turn resolution and the frame-driven turn execution the game plays. A move between two station tiles while undocked SHALL NOT dock: the queue keeps executing, no station screen opens, and the turn ends in normal play.

#### Scenario: Docking opens the station screen
- **WHEN** a turn's tick phase completes after the ship entered the station footprint from a non-station tile
- **THEN** the station screen is shown with the title `STATION`, the stat strip, the fuel tank, oxygen tank, action slots and scanner upgrade rows, and the `REFUEL` and `UNDOCK` buttons

#### Scenario: Each station tile triggers docking
- **WHEN** the ship moves from a non-station tile onto any of the four station footprint tiles
- **THEN** the move triggers docking: the queue stops, the tick phase runs once, and the station screen opens after it completes

#### Scenario: Moving between station tiles does not dock again
- **WHEN** the ship is undocked on one station tile and a move lands on another station tile
- **THEN** the move does not dock: the queue continues executing and no station screen opens

#### Scenario: Moving between station tiles in the frame-driven turn
- **WHEN** the ship is undocked on one station tile, the player queues a move to an adjacent station tile, submits the turn, and the turn executes frame by frame
- **THEN** the turn completes in normal play with the ship on the destination station tile and the station screen does not open

#### Scenario: Station screen waits for execution to finish
- **WHEN** the ship enters a station footprint tile mid-queue during turn execution
- **THEN** the remaining actions are skipped, the tick phase runs once, and the station screen is shown only after that phase completes

#### Scenario: World input is ignored on the station screen
- **WHEN** the station screen is shown and the player taps or hovers a world tile or presses a HUD action
- **THEN** the run state does not change

#### Scenario: Window resize keeps the station screen
- **WHEN** the window is resized while the station screen is shown
- **THEN** the station screen is redrawn at the new logical size and its buttons remain hit-testable

#### Scenario: Station screen offers no voluntary run end
- **WHEN** the station screen is shown
- **THEN** its buttons are `REFUEL` and `UNDOCK` only, with no `END RUN` button

## REMOVED Requirements

### Requirement: End run
**Reason**: Ending a run is a destructive action a player should never trigger by accident on the station screen; runs SHALL end only by loss (fuel or oxygen reaches zero away from the station). The `END RUN` button, the `"end-run"` screen action and the `RUN ENDED` outcome are removed.

**Migration**: None. There is no replacement voluntary end; the result screen is reached only by losing the run.
