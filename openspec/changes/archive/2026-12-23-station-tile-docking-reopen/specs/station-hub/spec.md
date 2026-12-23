# Spec Delta

## MODIFIED Requirements

### Requirement: Station screen on docking
When a turn's execution finishes with the ship on any tile of the station footprint and the run not lost, the game SHALL show the station screen over the frozen world with the title `STATION`, a compact stat strip (turns, salvage parts, fuel and oxygen against their current maxima), three upgrade rows, and the buttons `REFUEL`, `UNDOCK` and `END RUN`. Game input SHALL be ignored while it is shown except for those buttons and the upgrade buy buttons. This docking rule SHALL hold for both the instantaneous turn resolution and the frame-driven turn execution the game plays, so a move between two station tiles always re-opens the station screen after that turn's tick.

#### Scenario: Docking opens the station screen
- **WHEN** a turn's tick phase completes with the ship on any tile of the station footprint
- **THEN** the station screen is shown with the title `STATION`, the stat strip, the fuel tank, oxygen tank and action slots upgrade rows, and the `REFUEL`, `UNDOCK` and `END RUN` buttons

#### Scenario: Each station tile triggers docking
- **WHEN** the ship moves onto any of the four station footprint tiles
- **THEN** the move triggers docking: the queue stops, the tick phase runs once, and the station screen opens after it completes

#### Scenario: Moving between station tiles triggers docking
- **WHEN** the ship is undocked on one station tile and a move lands on another station tile
- **THEN** the move triggers docking again and the station screen opens

#### Scenario: Moving between station tiles in the frame-driven turn
- **WHEN** the ship is undocked on one station tile, the player queues a move to an adjacent station tile, submits the turn, and the turn executes frame by frame to its tick phase
- **THEN** the tick phase completes with the ship on the destination station tile and the station screen is shown without the ship first leaving the station footprint

#### Scenario: Station screen waits for execution to finish
- **WHEN** the ship reaches a station footprint tile mid-queue during turn execution
- **THEN** the remaining actions are skipped, the tick phase runs once, and the station screen is shown only after that phase completes

#### Scenario: World input is ignored on the station screen
- **WHEN** the station screen is shown and the player taps or hovers a world tile or presses a HUD action
- **THEN** the run state does not change

#### Scenario: Window resize keeps the station screen
- **WHEN** the window is resized while the station screen is shown
- **THEN** the station screen is redrawn at the new logical size and its buttons remain hit-testable
