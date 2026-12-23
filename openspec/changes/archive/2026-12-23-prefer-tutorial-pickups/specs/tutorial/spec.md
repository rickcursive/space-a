# Spec Delta

## MODIFIED Requirements

### Requirement: Path step highlights the next guided tile
The path step SHALL highlight one tile at a time with a blinking border: the first tile of a walkable route from the end of the current queue that fills the remaining action slots, prefers routes that pass the most pending ring pickups (O2 or fuel), and among those ends as close to the station as possible. Before the first Scan is queued, the route SHALL stay inside the known (visible) tiles; after it, unseen tiles are allowed. The route SHALL NOT revisit the ship's tile or an already queued tile. Only clicking the highlighted tile SHALL be accepted, and it SHALL queue one move along that route.

#### Scenario: First tile starts the guided route
- **WHEN** the tutorial begins on a new run
- **THEN** the highlighted tile is the first step of the guided route and clicking it queues one move

#### Scenario: The route ends closest to the station
- **WHEN** two walkable routes of the same length and the same number of pending ring pickups visited exist for the remaining action slots
- **THEN** the route whose end tile is the tile closest to the station is chosen

#### Scenario: The route stays inside the visible cluster before the first scan
- **WHEN** the path step is shown before any Scan has been queued in the tutorial
- **THEN** every tile on the guided route is a known tile

#### Scenario: The route prefers a pending ring pickup
- **WHEN** a walkable route fills the remaining action slots and visits more pending ring pickups than another route that ends closer to the station
- **THEN** the route visiting more pending ring pickups is chosen; among routes visiting the same pickups, the one reaching a pickup earliest is preferred

#### Scenario: The route collects both pickups on the left in one turn
- **WHEN** the ship is at the centre with one pending ring pickup at the top-left and the other at the bottom-left
- **THEN** the first tile goes up, followed by left, down and down, visiting both pickups in one turn

#### Scenario: The route turns towards the nearest pickup
- **WHEN** the ship is at the centre with fuel at the bottom-left and O2 at the top-right
- **THEN** the first tile goes left and the next tile goes down towards the fuel canister

#### Scenario: The route continues tile by tile
- **WHEN** the player clicks the highlighted tiles
- **THEN** each click queues the next step of the guided route until the queue holds N actions

#### Scenario: Only the highlighted tile is accepted
- **WHEN** the path step is shown and the player clicks any other tile, the Scan slot or Submit
- **THEN** nothing changes and the tutorial stays on the path step

#### Scenario: The guided tile border blinks
- **WHEN** the path step is shown and frames advance
- **THEN** the highlighted tile's border alternates between visible and hidden over time

#### Scenario: The queue fills to all N actions
- **WHEN** the player clicks the highlighted tiles until the queue holds N actions
- **THEN** the tutorial moves to the Submit step
