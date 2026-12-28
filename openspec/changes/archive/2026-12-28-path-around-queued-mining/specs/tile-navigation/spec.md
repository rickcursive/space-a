# Spec Delta

## ADDED Requirements

### Requirement: Queued laser opens its mineable tile for routing
While the action queue holds a `Laser` targeting a known mineable tile, SHALL
treat that tile as passable for the rest of the current turn in path selection:
reachable highlight, hover preview, destination commit, the reachable outline,
and the approach path of a queued mine. An armed but unqueued `Laser` and a
queued action from an earlier turn SHALL NOT make it passable. Resolution SHALL
keep the existing blocked-move rule when the queued laser did not exhaust the
tile.

#### Scenario: Queued laser opens a mineable tile for routing
- **WHEN** a known mineable tile lies on the direct route to a reachable
  destination and the action queue holds a `Laser` targeting that tile
- **THEN** the tile is highlighted as reachable, the hover preview and
  committed path pass through it, and the outline includes it instead of
  cutting it out

#### Scenario: Armed laser does not open a tile
- **WHEN** `Laser` is armed but not queued and the player selects a destination
  whose shortest path crosses the armed target's tile
- **THEN** the tile remains an obstacle and the path routes around it or the
  destination is not reachable

#### Scenario: The exemption ends with the turn
- **WHEN** the turn has resolved and the queue no longer holds a `Laser`
  targeting a mineable tile that is still present
- **THEN** the tile blocks path selection again as known debris

#### Scenario: Passing through a tile the laser did not exhaust still bumps
- **WHEN** the queue holds a `Laser` on a mineable tile followed by a move
  entering that tile and the laser hit leaves the tile in place
- **THEN** resolution applies the blocked-move rule and the ship does not enter
  the tile
