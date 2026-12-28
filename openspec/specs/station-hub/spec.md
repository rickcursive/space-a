# station-hub Specification

## Purpose

Defines the space station as the ship's home base: docking and the station menu, free oxygen refill, fuel refill paid in scrap, undocking, and scrap as the station currency.

## Requirements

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

### Requirement: Every undock glides the station on the hop ladder
Every `UNDOCK` of a run SHALL glide the station to a new footprint, with the reach set by a fixed ladder that grows 16 tiles per hop (no upper cap).

#### Scenario: First undock moves the station
- **WHEN** the player activates `UNDOCK` for the first time in a run
- **THEN** the station leaves its initial footprint, glides along a cardinal path, and settles on a new 2x2 footprint 32 tiles away

#### Scenario: Later undocks glide the station again
- **WHEN** the player docks again and activates `UNDOCK` after the station has already moved at least once
- **THEN** the station leaves its current footprint, glides along a cardinal path, and settles on a new 2x2 footprint on the next ladder reach

#### Scenario: Hop reach follows the ladder
- **WHEN** the station has glided `k` times and the player undocks again
- **THEN** the new destination lies on the depth-`32 + 16 * k` BFS frontier from the current anchor

#### Scenario: Ladder has no upper cap
- **WHEN** the run makes many undocks
- **THEN** each glide's reach is 16 tiles longer than the previous one, with no maximum hop count

#### Scenario: Glide costs no resources and does not tick
- **WHEN** the station glides after `UNDOCK`
- **THEN** the turn counter, fuel and oxygen are unchanged, and no world tick occurs

#### Scenario: Input is frozen during the glide
- **WHEN** the station is gliding
- **THEN** tile taps, hovers, HUD actions and screen buttons do not change the run state until the glide ends

#### Scenario: The undock save is not blocked by the glide
- **WHEN** the player activates `UNDOCK` and the glide starts
- **THEN** the updated run state, including the moved station anchor, cleared footprint and hop count, is saved immediately rather than waiting for the glide to finish

### Requirement: Station destination and path rule on the hop frontier
The station's destination SHALL be chosen deterministically from the world seed and the turn counter at undock, on the BFS frontier at the current hop's reach (or on the deepest reachable layer when that frontier is empty). Its path SHALL be the shortest cardinal path found by the player's bounded BFS, with unseen tiles passable and only known obstacle clusters of 3+ connected tiles blocking. Tiles holding a placed freighter part SHALL block the station's path and SHALL NOT be chosen as its destination.

#### Scenario: Destination is seed and turn deterministic
- **WHEN** the same seed and turn counter undock the station on the same hop
- **THEN** the station chooses the same destination and path every time

#### Scenario: Small obstacle clusters do not block the station
- **WHEN** the station's path would cross a known debris cluster of one or two connected tiles
- **THEN** those tiles do not block the path

#### Scenario: Large obstacle clusters block the station
- **WHEN** the station's path would cross a known debris cluster of three or more connected tiles
- **THEN** the path routes around the cluster

#### Scenario: Unseen tiles are passable for the station
- **WHEN** the station's shortest path crosses unseen tiles
- **THEN** the path may include them and the station does not stop at them

#### Scenario: Station picks a destination on the current hop's frontier
- **WHEN** the station computes its destination from the anchor on hop `h`
- **THEN** the chosen tile lies on the depth-`32 + 16 * (h - 1)` BFS frontier, or on the deepest reachable layer if the frontier is empty

#### Scenario: Placed freighter parts block the station glide
- **WHEN** the station computes its glide destination and path and a candidate tile holds a placed freighter part
- **THEN** that tile neither lies on the chosen path nor is chosen as the destination

### Requirement: Station glide animates only visible positions
A station glide position SHALL be visible when any of the four tiles of the station footprint at that position is visited. The glide SHALL animate only through the visible part of its route, ending when the station would leave the last visible position.

#### Scenario: Glide ends at the last visible position
- **WHEN** the station glides along a route whose positions become unseen after the last visible one
- **THEN** the station animates up to that last visible position, dwells there for its normal beat, and the glide ends with the station settled on its destination anchor while the remaining route is not animated

#### Scenario: Visible through fog to visible then fog plays to the later visible position
- **WHEN** the glide route is visible, then unseen, then visible again, then unseen
- **THEN** the glide plays through the later visible stretch and ends after leaving its last visible position, not at the first fog stretch

#### Scenario: Fully visible route plays in full
- **WHEN** every position on the glide route is visible
- **THEN** the glide plays its full length with the same duration as before

#### Scenario: Unseen start route ends after the first beat
- **WHEN** no position on the glide route beyond the station's starting position is visible
- **THEN** the glide ends after the station's first beat at the start position

### Requirement: Skipping unseen glide steps keeps the run state
Ending the glide early SHALL NOT change the destination anchor, the cleared footprint, fog knowledge, saves, input freezing or resource and tick costs.

#### Scenario: Skipping unseen steps keeps the run state
- **WHEN** the glide ends early because of fog
- **THEN** the destination anchor, cleared footprint, fog knowledge and resources are the same as for a full glide, and input is unfrozen

### Requirement: Station glide leaves old footprint empty
When the station starts its glide, its previous 2x2 footprint SHALL become empty space. The station's new footprint SHALL resolve to the station kind while it rests there.

#### Scenario: Old footprint clears
- **WHEN** the station begins gliding away from its footprint
- **THEN** all four tiles of the old footprint become empty space

#### Scenario: New footprint becomes the station
- **WHEN** the station settles on its destination
- **THEN** the destination 2x2 footprint tiles resolve to the station kind

#### Scenario: Repeated hops clear every previous footprint
- **WHEN** the station glides a second or later time
- **THEN** the footprint it leaves becomes empty space and the earlier cleared footprints stay empty space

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

### Requirement: Scrap from mining
Every run SHALL start with zero scrap. A laser hit on a mineable debris tile SHALL add exactly one scrap with a 50% chance (the static tutorial debris at `(-1,-1)` always adds one). Scrap SHALL only be spent at the station on refuel and upgrades. Moving onto any passable tile SHALL NOT change scrap, fuel or oxygen. The cockpit SHALL show the scrap counter as the scrap icon followed by its number, and the tutorial highlights it with the scrap cue.

#### Scenario: Run starts with no scrap
- **WHEN** a new run starts from `START` or `PLAY AGAIN`
- **THEN** the ship has 0 scrap

#### Scenario: Mining debris grants scrap
- **WHEN** a laser hit on a mineable debris tile rolls its scrap outcome
- **THEN** scrap increases by 1

#### Scenario: No pickup grants scrap
- **WHEN** the ship moves onto any passable tile
- **THEN** scrap is unchanged

#### Scenario: Only mining adds scrap
- **WHEN** a turn contains only moves, scans and pings
- **THEN** scrap is unchanged
