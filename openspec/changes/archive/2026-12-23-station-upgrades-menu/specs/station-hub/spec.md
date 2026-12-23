# Spec Delta

## MODIFIED Requirements

### Requirement: Station screen on docking
When a turn's execution finishes with the ship on the station tile and the run not lost, the game SHALL show the station screen over the frozen world with the title `STATION`, a compact stat strip (turns, salvage parts, fuel and oxygen against their current maxima), three upgrade rows, and the buttons `REFUEL`, `UNDOCK` and `END RUN`. Game input SHALL be ignored while it is shown except for those buttons and the upgrade buy buttons.

#### Scenario: Docking opens the station screen
- **WHEN** a turn's tick phase completes with the ship on the station tile
- **THEN** the station screen is shown with the title `STATION`, the stat strip, the fuel tank, oxygen tank and action slots upgrade rows, and the `REFUEL`, `UNDOCK` and `END RUN` buttons

#### Scenario: Station screen waits for execution to finish
- **WHEN** the ship reaches the station tile mid-queue during turn execution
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
- **WHEN** the ship arrives on the station tile with oxygen below the current maximum
- **THEN** oxygen is restored to the maximum oxygen when the station screen opens

#### Scenario: Upgraded oxygen tank refills on docking
- **WHEN** the ship owns oxygen tank levels and arrives with oxygen below the upgraded maximum
- **THEN** oxygen is restored to the upgraded maximum oxygen when the station screen opens

#### Scenario: Fuel is not refilled automatically
- **WHEN** the ship arrives on the station tile with fuel below the current maximum
- **THEN** fuel is unchanged when the station screen opens

#### Scenario: Docking on empty tanks is safe
- **WHEN** the tick on the docking turn brings fuel or oxygen to zero
- **THEN** the run is not lost and the station screen is shown

### Requirement: Refuel costs salvage parts
`REFUEL` SHALL restore fuel to the ship's current maximum fuel (the upgraded cap if fuel tank levels are owned) and deduct 3 salvage parts. The option SHALL be disabled when fuel is already at the current maximum or the player holds fewer than 3 salvage parts, and a disabled `REFUEL` SHALL NOT change the run state.

#### Scenario: Refuel buys a full tank
- **WHEN** the player activates `REFUEL` with at least 3 salvage parts and fuel below the current maximum
- **THEN** fuel becomes the current maximum fuel and salvage parts decrease by 3

#### Scenario: Refuel fills an upgraded tank
- **WHEN** the player owns fuel tank levels and activates `REFUEL`
- **THEN** fuel becomes the upgraded maximum fuel and salvage parts decrease by 3

#### Scenario: Refuel is disabled when fuel is full
- **WHEN** fuel is already at the current maximum and the station screen is shown
- **THEN** the `REFUEL` option is disabled

#### Scenario: Refuel is disabled without enough parts
- **WHEN** the player holds fewer than 3 salvage parts and the station screen is shown
- **THEN** the `REFUEL` option is disabled

#### Scenario: Disabled refuel does nothing
- **WHEN** the player activates a disabled `REFUEL`
- **THEN** fuel, oxygen and salvage parts are unchanged

#### Scenario: Refuel leaves the rest of the run untouched
- **WHEN** the player activates `REFUEL`
- **THEN** oxygen, the turn counter and the ship position are unchanged

## ADDED Requirements

### Requirement: Station upgrade rows
The station screen SHALL show one row per upgrade track with the track name, its current level against its maximum, the effect of the next level, and a buy button showing the next level's price. A row's buy button SHALL be disabled when the track is at its maximum level or the player holds fewer than that price in salvage parts.

#### Scenario: Upgrade row shows level and price
- **WHEN** the station screen is shown with the fuel tank at level 1 and 10 salvage parts
- **THEN** the fuel tank row shows level `1/5`, the next effect `+4 FUEL`, and an enabled buy button priced at 6 parts

#### Scenario: Upgrade row disables when unaffordable
- **WHEN** the station screen is shown with 2 salvage parts
- **THEN** every upgrade row's buy button is disabled at its next price

#### Scenario: Upgrade row shows maximum level
- **WHEN** the action slots track has both levels and the station screen is shown
- **THEN** the action slots row shows `2/2` and its buy button is disabled

#### Scenario: Buying from the station screen updates the row
- **WHEN** the player activates an enabled upgrade buy button
- **THEN** the track level rises by one, salvage parts decrease by the price, and the row shows the new level and next price
