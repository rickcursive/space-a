# Spec Delta

## REMOVED Requirements

### Requirement: First undock glides the station away
**Reason**: Replaced by repeatable glides on a widening hop ladder; only the first undock moving the station no longer holds.
**Migration**: Use `Every undock glides the station on the hop ladder` in `station-hub`.

### Requirement: Station destination and path rule
**Reason**: The fixed depth-32 frontier is replaced by the hop ladder's reach.
**Migration**: Use `Station destination and path rule on the hop frontier` in `station-hub`.

## ADDED Requirements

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
The station's destination SHALL be chosen deterministically from the world seed and the turn counter at undock, on the BFS frontier at the current hop's reach (or on the deepest reachable layer when that frontier is empty). Its path SHALL be the shortest cardinal path found by the player's bounded BFS, with unseen tiles passable and only known obstacle clusters of 3+ connected tiles blocking.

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

## MODIFIED Requirements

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
