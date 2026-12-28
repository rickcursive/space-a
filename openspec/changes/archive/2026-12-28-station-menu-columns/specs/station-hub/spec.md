# Spec Delta

## MODIFIED Requirements

### Requirement: Station screen on docking
When a turn's execution moves the ship from a non-station tile onto any tile of the station footprint and the run is not lost, the game SHALL stop the queue at that move, run one tick and show the station screen over the frozen world with the title `STATION`, a header wallet showing the scrap held, the fuel, oxygen, action slots and scanner upgrade views, and the buttons `REFUEL` and `UNDOCK`. Game input SHALL be ignored while it is shown except for those buttons and the upgrade buy controls. This docking rule SHALL hold for both the instantaneous turn resolution and the frame-driven turn execution the game plays. A move between two station tiles while undocked SHALL NOT dock: the queue keeps executing, no station screen opens, and the turn ends in normal play.

#### Scenario: Docking opens the station screen
- **WHEN** a turn's tick phase completes after the ship entered the station footprint from a non-station tile
- **THEN** the station screen is shown with the title `STATION`, the header scrap wallet, the fuel, oxygen, action slots and scanner upgrade views, and the `REFUEL` and `UNDOCK` buttons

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

### Requirement: Undock returns to play
`UNDOCK` SHALL close the station screen and return to the playing screen with the ship on the station tile it docked on. On subsequent turns the ship SHALL be free to move off the station footprint, and undocking SHALL NOT refill any resource. On the first undock of a run the station additionally glides away to a new destination, leaving the ship where it docked.

#### Scenario: Undock returns to the world
- **WHEN** the player activates `UNDOCK`
- **THEN** the station screen closes and the playing screen is shown with the ship still on the station tile where it docked

#### Scenario: Moves off the station execute after undocking
- **WHEN** the player submits a move away from the station footprint after undocking
- **THEN** the ship moves off the station footprint as a normal move

#### Scenario: Undocking does not refill
- **WHEN** the player activates `UNDOCK`
- **THEN** fuel, oxygen and scrap keep the values they had when the station screen was shown

#### Scenario: Ship stays behind when the station glides
- **WHEN** the first undock glides the station to its new destination
- **THEN** the ship remains on the tile where it docked and that tile is no longer part of the station footprint

## REMOVED Requirements

### Requirement: Refuel costs salvage parts
**Reason**: The currency is scrap everywhere; the option also now shows its 3-scrap price on the station screen.
**Migration**: Use `Refuel costs scrap` in `station-hub`.

### Requirement: Station upgrade rows
**Reason**: Replaced by `Station upgrade views`: the station reuses the cockpit's fuel, oxygen, queue and scan icon views instead of a text table.
**Migration**: Use `Station upgrade views` in `station-hub`.

## ADDED Requirements

### Requirement: Refuel costs scrap
`REFUEL` SHALL restore fuel to the ship's current maximum fuel (the upgraded cap if fuel tank levels are owned) and deduct 3 scrap. The option SHALL be disabled when fuel is already at the current maximum or the player holds fewer than 3 scrap, and a disabled `REFUEL` SHALL NOT change the run state. The station screen SHALL show the 3-scrap price on the `REFUEL` option.

#### Scenario: Refuel buys a full tank
- **WHEN** the player activates `REFUEL` with at least 3 scrap and fuel below the current maximum
- **THEN** fuel becomes the current maximum fuel and scrap decreases by 3

#### Scenario: Refuel fills an upgraded tank
- **WHEN** the player owns fuel tank levels and activates `REFUEL`
- **THEN** fuel becomes the upgraded maximum fuel and scrap decreases by 3

#### Scenario: Refuel is disabled when fuel is full
- **WHEN** fuel is already at the current maximum and the station screen is shown
- **THEN** the `REFUEL` option is disabled

#### Scenario: Refuel is disabled without enough scrap
- **WHEN** the player holds fewer than 3 scrap and the station screen is shown
- **THEN** the `REFUEL` option is disabled

#### Scenario: Disabled refuel does nothing
- **WHEN** the player activates a disabled `REFUEL`
- **THEN** fuel, oxygen and scrap are unchanged

#### Scenario: Refuel leaves the rest of the run untouched
- **WHEN** the player activates `REFUEL`
- **THEN** oxygen, the turn counter and the ship position are unchanged

#### Scenario: Refuel shows its scrap price
- **WHEN** the station screen is shown
- **THEN** the `REFUEL` option shows the scrap glyph with its price `3`

### Requirement: Fuel and oxygen station views
The fuel and oxygen upgrade views SHALL reuse the cockpit's resource sprite and gauge: each SHALL show the sprite, a gauge filled to the current amount against the maximum, the current amount and the track level against its maximum.

#### Scenario: Fuel view shows gauge, amount and level
- **WHEN** the station screen is shown with the fuel tank at level 1, 20 of 46 fuel and 10 scrap
- **THEN** the fuel view shows the fuel sprite, a gauge filled to 20 of 46, the amount `20`, the level `1/5` and an enabled price pill showing 6 scrap

#### Scenario: Oxygen view shows gauge, amount and level
- **WHEN** the station screen is shown with 4 of 8 oxygen and the oxygen tank at level 0
- **THEN** the oxygen view shows the oxygen sprite, a gauge filled to 4 of 8, the amount `4`, the level `0/5` and an enabled price pill showing 3 scrap

#### Scenario: Fuel view shows maximum level
- **WHEN** the fuel tank owns all 5 levels and the station screen is shown
- **THEN** the fuel view shows `5/5` and its price pill is disabled and shows `MAX`

### Requirement: Action slots station view
The action slots upgrade view SHALL reuse the cockpit queue row: the `Q` label, the queue slot cells whose count follows the action limit, the level against the maximum and a scrap price pill.

#### Scenario: Action slots view shows the queue cells and level
- **WHEN** the station screen is shown with the action slots at level 0 and 6 scrap
- **THEN** the action slots view shows the `Q` label, four queue slot cells, the level `0/2` and an enabled price pill showing 3 scrap

#### Scenario: Action slots view shows maximum level
- **WHEN** the action slots track has both levels and the station screen is shown
- **THEN** the action slots view shows the six slot cells, `2/2`, and its price pill is disabled and shows `MAX`

### Requirement: Ability upgrade station view
The scanner upgrade view SHALL be a row like the tank and action slots views, drawn with the scan ring icon used by the ability bar, its level against the maximum and a scrap price pill. Any future ability upgrade (ping, mining laser) SHALL join the body as an additional row without changing the fuel, oxygen and action slots views.

#### Scenario: Scanner row shows its level and price
- **WHEN** the station screen is shown with the scanner at its starting level and 6 scrap
- **THEN** the scanner row shows the scan ring icon, the level `0/4` and an enabled price pill showing 5 scrap

#### Scenario: Scanner row shows maximum level
- **WHEN** the scanner is at level 4 and the station screen is shown
- **THEN** the scanner row shows `4/4` and its price pill is disabled and shows `MAX`

### Requirement: Upgrade buy controls
Every station upgrade view SHALL show the next level's price as a scrap glyph with the number, and its buy control SHALL be disabled when the track is at its maximum level or the player holds fewer than that price in scrap. Buying SHALL raise the level by one, deduct the price from scrap and update the view.

#### Scenario: Upgrade view disables when unaffordable
- **WHEN** the station screen is shown with 2 scrap
- **THEN** every upgrade view's price pill is disabled at its next price

#### Scenario: Buying from the station screen updates the view
- **WHEN** the player activates an enabled upgrade buy control
- **THEN** the track level rises by one, scrap decreases by the price, and the view shows the new level and next price

### Requirement: Station header and currency
On the station screen the currency SHALL be named scrap and shown with the scrap sprite: the panel header SHALL show a scrap wallet (sprite and count) and the old text stat strip (turns, parts, fuel and oxygen maxima) SHALL NOT be drawn.

#### Scenario: Station screen names the currency scrap
- **WHEN** the station screen is shown with 12 scrap
- **THEN** the header wallet shows the scrap sprite with the count `12`, and the screen uses the word scrap, never parts or salvage

#### Scenario: Station screen has no stat strip
- **WHEN** the station screen is shown
- **THEN** the panel title is `STATION` and no text stat strip (turns, parts, fuel and oxygen maxima) is drawn
