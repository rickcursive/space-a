# Spec Delta

## MODIFIED Requirements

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
- **THEN** fuel, oxygen and salvage parts keep the values they had when the station screen was shown

#### Scenario: Ship stays behind when the station glides
- **WHEN** the first undock glides the station to its new destination
- **THEN** the ship remains on the tile where it docked and that tile is no longer part of the station footprint

## ADDED Requirements

### Requirement: First undock glides the station away
On the first `UNDOCK` of a run, the station SHALL move to a new destination tile 32 tiles away from its current anchor along a cardinal path, and its tile-by-tile glide SHALL be a purely visual animation. The station SHALL then remain at that new footprint for the rest of the run. Later docks and undocks SHALL NOT move the station again.

#### Scenario: First undock moves the station
- **WHEN** the player activates `UNDOCK` for the first time in a run
- **THEN** the station leaves its initial footprint, glides along a cardinal path, and settles on a new 2x2 footprint 32 tiles away

#### Scenario: Later undocks leave the station in place
- **WHEN** the player docks again and activates `UNDOCK` after the station has already moved once
- **THEN** the station stays on its current footprint and only the station screen closes

#### Scenario: Glide costs no resources and does not tick
- **WHEN** the station glides after `UNDOCK`
- **THEN** the turn counter, fuel and oxygen are unchanged, and no world tick occurs

#### Scenario: Input is frozen during the glide
- **WHEN** the station is gliding
- **THEN** tile taps, hovers, HUD actions and screen buttons do not change the run state until the glide ends

#### Scenario: The undock save is not blocked by the glide
- **WHEN** the player activates `UNDOCK` and the glide starts
- **THEN** the updated run state, including the moved station anchor and cleared footprint, is saved immediately rather than waiting for the glide to finish

### Requirement: Station destination and path rule
The station's destination SHALL be chosen deterministically from the world seed and the turn counter at undock. Its path SHALL be the shortest cardinal path found by the player's bounded BFS (unseen tiles passable, only known obstacles blocking), with obstacle clusters smaller than 3 connected tiles ignored. The destination SHALL lie on the depth-32 BFS frontier, or on the deepest reachable layer when the frontier is empty.

#### Scenario: Destination is seed and turn deterministic
- **WHEN** the same seed and turn counter undock the station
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

#### Scenario: Station picks a depth-32 destination
- **WHEN** the station computes its destination from the anchor
- **THEN** the chosen tile lies on the depth-32 BFS frontier, or on the deepest reachable layer if the frontier is empty

### Requirement: Station glide leaves old footprint empty
When the station starts its glide, its previous 2x2 footprint SHALL become empty space. The station's new footprint SHALL resolve to the station kind while it rests there.

#### Scenario: Old footprint clears
- **WHEN** the station begins gliding away from its footprint
- **THEN** all four tiles of the old footprint become empty space

#### Scenario: New footprint becomes the station
- **WHEN** the station settles on its destination
- **THEN** the destination 2x2 footprint tiles resolve to the station kind
