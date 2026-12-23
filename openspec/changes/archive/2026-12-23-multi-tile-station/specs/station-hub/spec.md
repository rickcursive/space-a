# Spec Delta

## MODIFIED Requirements

### Requirement: Station screen on docking
When a turn's execution finishes with the ship on any tile of the station footprint and the run not lost, the game SHALL show the station screen over the frozen world with the title `STATION`, a compact stat strip (turns, salvage parts, fuel and oxygen against their current maxima), three upgrade rows, and the buttons `REFUEL`, `UNDOCK` and `END RUN`. Game input SHALL be ignored while it is shown except for those buttons and the upgrade buy buttons.

#### Scenario: Docking opens the station screen
- **WHEN** a turn's tick phase completes with the ship on any tile of the station footprint
- **THEN** the station screen is shown with the title `STATION`, the stat strip, the fuel tank, oxygen tank and action slots upgrade rows, and the `REFUEL`, `UNDOCK` and `END RUN` buttons

#### Scenario: Each station tile triggers docking
- **WHEN** the ship moves onto any of the four station footprint tiles
- **THEN** the move triggers docking: the queue stops, the tick phase runs once, and the station screen opens after it completes

#### Scenario: Moving between station tiles triggers docking
- **WHEN** the ship is undocked on one station tile and a move lands on another station tile
- **THEN** the move triggers docking again and the station screen opens

#### Scenario: Station screen waits for execution to finish
- **WHEN** the ship reaches a station footprint tile mid-queue during turn execution
- **THEN** the remaining actions are skipped, the tick phase runs once, and the station screen is shown only after that phase completes

#### Scenario: World input is ignored on the station screen
- **WHEN** the station screen is shown and the player taps or hovers a world tile or presses a HUD action
- **THEN** the run state does not change

#### Scenario: Window resize keeps the station screen
- **WHEN** the window is resized while the station screen is shown
- **THEN** the station screen is redrawn at the new logical size and its buttons remain hit-testable

### Requirement: Free oxygen refill on docking
On every docking, before the station screen is shown, oxygen SHALL be restored to the ship's current maximum oxygen (the upgraded cap if oxygen tank levels are owned) at no cost, and fuel SHALL NOT be refilled automatically. A docking tick that brings fuel or oxygen to zero SHALL NOT lose the run.

#### Scenario: Oxygen refills on docking
- **WHEN** the ship arrives on any tile of the station footprint with oxygen below the current maximum
- **THEN** oxygen is restored to the maximum oxygen when the station screen opens

#### Scenario: Upgraded oxygen tank refills on docking
- **WHEN** the ship owns oxygen tank levels and arrives with oxygen below the upgraded maximum
- **THEN** oxygen is restored to the upgraded maximum oxygen when the station screen opens

#### Scenario: Fuel is not refilled automatically
- **WHEN** the ship arrives on any tile of the station footprint with fuel below the current maximum
- **THEN** fuel is unchanged when the station screen opens

#### Scenario: Docking on empty tanks is safe
- **WHEN** the tick on the docking turn brings fuel or oxygen to zero
- **THEN** the run is not lost and the station screen is shown

### Requirement: Undock returns to play
`UNDOCK` SHALL close the station screen and return to the playing screen with the ship on the station tile it docked on. On subsequent turns the ship SHALL be free to move off the station footprint, and undocking SHALL NOT refill any resource.

#### Scenario: Undock returns to the world
- **WHEN** the player activates `UNDOCK`
- **THEN** the station screen closes and the playing screen is shown with the ship still on the station tile where it docked

#### Scenario: Moves off the station execute after undocking
- **WHEN** the player submits a move away from the station footprint after undocking
- **THEN** the ship moves off the station footprint as a normal move

#### Scenario: Undocking does not refill
- **WHEN** the player activates `UNDOCK`
- **THEN** fuel, oxygen and salvage parts keep the values they had when the station screen was shown
