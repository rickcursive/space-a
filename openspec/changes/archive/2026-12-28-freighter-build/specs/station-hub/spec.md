## MODIFIED Requirements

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
