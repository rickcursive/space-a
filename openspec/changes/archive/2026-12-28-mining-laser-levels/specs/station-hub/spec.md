# Spec Delta

## MODIFIED Requirements

### Requirement: Station screen on docking
When a turn's execution moves the ship from a non-station tile onto any tile of the station footprint and the run is not lost, the game SHALL stop the queue at that move, run one tick and show the station screen over the frozen world with the title `STATION`, a header wallet showing the scrap held, the fuel, oxygen, action slots, scanner and mining laser upgrade views, and the buttons `REFUEL` and `UNDOCK`. Game input SHALL be ignored while it is shown except for those buttons and the upgrade buy controls. This docking rule SHALL hold for both the instantaneous turn resolution and the frame-driven turn execution the game plays. A move between two station tiles while undocked SHALL NOT dock: the queue keeps executing, no station screen opens, and the turn ends in normal play.

#### Scenario: Docking opens the station screen
- **WHEN** a turn's tick phase completes after the ship entered the station footprint from a non-station tile
- **THEN** the station screen is shown with the title `STATION`, the header scrap wallet, the fuel, oxygen, action slots, scanner and mining laser upgrade views, and the `REFUEL` and `UNDOCK` buttons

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

### Requirement: Ability upgrade station view
The scanner and mining laser upgrade views SHALL each be a row like the tank and action slots views, drawn with the icon used by the ability bar for that ability (the scan ring icon for the scanner, the laser icon for the mining laser), the track's level against the maximum and a scrap price pill. Both rows SHALL join the body as additional rows without changing the fuel, oxygen and action slots views.

#### Scenario: Scanner row shows its level and price
- **WHEN** the station screen is shown with the scanner at its starting level and 6 scrap
- **THEN** the scanner row shows the scan ring icon, the level `0/4` and an enabled price pill showing 5 scrap

#### Scenario: Scanner row shows maximum level
- **WHEN** the scanner is at level 4 and the station screen is shown
- **THEN** the scanner row shows `4/4` and its price pill is disabled and shows `MAX`

#### Scenario: Laser row shows its level and price
- **WHEN** the station screen is shown with the mining laser at its starting level and 6 scrap
- **THEN** the laser row shows the laser icon, the level `0/4` and an enabled price pill showing 5 scrap

#### Scenario: Laser row shows maximum level
- **WHEN** the mining laser is at level 4 and the station screen is shown
- **THEN** the laser row shows `4/4` and its price pill is disabled and shows `MAX`

#### Scenario: Laser row sits beside the scanner row
- **WHEN** the station screen is shown
- **THEN** the laser row shares the sprite, level and pill columns of the fuel, oxygen, action slots and scanner rows and shows no gauge
