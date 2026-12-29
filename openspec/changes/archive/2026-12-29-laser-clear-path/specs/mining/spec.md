# Spec Delta

## MODIFIED Requirements

### Requirement: Laser targets a mineable tile within laser range
While Laser is armed, selecting a known mineable tile with a firing tile reachable within the reduced budget and a clear shot SHALL append the shortest path to it followed by `Laser` on the mineable tile, else the tile SHALL NOT be committable. The marker SHALL be drawn on the targeted mineable tile. The laser range is the cross of radius `1 + laser level` around the ship: tiles on the ship's row or column only, no diagonal.

#### Scenario: Mining an adjacent tile queues path and laser
- **WHEN** Laser is armed and the player clicks a known mineable tile with a reachable adjacent tile
- **THEN** the path to that adjacent tile followed by `Laser` is appended to the queue and Laser is disarmed

#### Scenario: Mining from the current tile needs no move
- **WHEN** Laser is armed, the queue ends on a tile adjacent to a known mineable tile, and the player clicks that mineable tile
- **THEN** only `Laser` is appended to the queue

#### Scenario: Unreachable mineable tile is not committable
- **WHEN** Laser is armed and the player clicks a mineable tile with no tile within laser range reachable within the reduced budget
- **THEN** no path or action is appended and Laser stays armed

#### Scenario: Higher laser level lets the ship fire from further away
- **WHEN** the laser is at level 1 (range 2) and the player clicks a known mineable tile with an empty tile on the same row or column two tiles away reachable within the reduced budget
- **THEN** the path to that tile followed by `Laser` is appended to the queue and Laser is disarmed

#### Scenario: Diagonal tiles are outside the diamond
- **WHEN** the laser is at level 1 (range 2) and the only reachable tiles adjacent to a known mineable tile are its four diagonal neighbours
- **THEN** that mineable tile is not committable and Laser stays armed

#### Scenario: Last slot queues laser on an adjacent mineable tile
- **WHEN** the queue holds `N - 1` actions, a known mineable tile is within laser range of the queue-end tile (adjacent at laser level 0) with a clear shot, and the player activates the Laser slot
- **THEN** one `Laser` targeting that mineable tile is appended to the queue and Laser is not armed

#### Scenario: Last slot without an adjacent mineable tile arms laser
- **WHEN** the queue holds `N - 1` actions, no known mineable tile is within laser range of the queue-end tile with a clear shot, and the player activates the Laser slot
- **THEN** Laser becomes armed and the queue is unchanged

#### Scenario: Last slot skips a blocked mineable tile
- **WHEN** the queue holds `N - 1` actions and the only known mineable tile within laser range of the queue-end tile has a blocking object between them
- **THEN** no `Laser` is appended and Laser becomes armed

#### Scenario: Blocked mineable tile is not committable from the blocked side
- **WHEN** Laser is armed, the laser is at level 1 (range 2), and a blocking object sits on the only reachable tile on the same row or column between the ship and a known mineable tile
- **THEN** that mineable tile is not committable and Laser stays armed

#### Scenario: Blocked mineable tile can be mined from a clear firing tile
- **WHEN** Laser is armed, a blocking object sits between the ship and a known mineable tile at range 2, and a reachable tile on the mineable tile's side of the object is adjacent to it on the same row or column
- **THEN** the path to that firing tile followed by `Laser` is appended to the queue and Laser is disarmed

### Requirement: Out-of-range laser does not fire
Executing a `Laser` action SHALL only fire when the targeted tile is a mineable tile within the current laser range of the ship, and the beam does not meet a non-mineable blocking object before it. When the target is not a mineable tile within range, or the beam meets a non-mineable blocker first, no laser fires at the target: no laser cue plays, no cycle is consumed, no yield is granted and the tile is unchanged. The action still consumes its action slot and no fuel. Executing `Laser` SHALL reveal the tiles its beam crosses as defined by the beam rule.

#### Scenario: Out-of-range shot after a bumped move does nothing
- **WHEN** a queued `Laser` targets a mineable tile that is outside the laser range of the ship at the moment the action executes
- **THEN** no laser cue plays, the tile keeps its remaining cycles, resources are unchanged and the ship stays in place

#### Scenario: In-range shot fires
- **WHEN** a queued `Laser` targets a mineable tile within the laser range of the ship at the moment the action executes
- **THEN** the laser cue plays, the hit cycle resolves and its yield is granted as defined by the mining yield rules

#### Scenario: A diagonal shot does not fire
- **WHEN** a queued `Laser` targets a known mineable tile diagonally adjacent to the ship at laser level 1 (range 2)
- **THEN** no laser cue plays, the tile keeps its remaining cycles, resources are unchanged and the ship stays in place

#### Scenario: Blocked shot does not fire
- **WHEN** a queued `Laser` targets a mineable tile within range while a blocking object lies strictly between the ship and the tile at the moment the action executes
- **THEN** no laser cue plays, the tile keeps its remaining cycles, resources are unchanged and the ship stays in place

#### Scenario: A cleared obstruction opens the shot
- **WHEN** a blocking object between the ship and a mineable tile is exhausted before the queued `Laser` executes and the tile is still within range
- **THEN** the laser fires and the tile's hit cycle resolves

## ADDED Requirements

### Requirement: Laser shot path is unobstructed
A `Laser` shot SHALL be valid only when the target lies on the ship's row or column and every tile strictly between the ship and the target is empty, without a known blocking object. A blocking object is any tile that blocks movement (non-mineable debris, mineable debris, ice, a freighter part) and the station; unseen tiles and empty space do not obstruct the shot. The same clear-path rule SHALL apply wherever a mineable tile's firing tile is chosen.

#### Scenario: Non-mineable debris blocks the shot
- **WHEN** the ship is two tiles from a mineable tile on the same row with a non-mineable debris tile between them
- **THEN** the target is not a valid firing target from the ship's tile

#### Scenario: Mineable tile blocks the shot beyond it
- **WHEN** the ship is two tiles from a mineable tile on the same row with another mineable debris or ice tile between them
- **THEN** the target is not a valid firing target from the ship's tile

#### Scenario: Station blocks the shot
- **WHEN** the station lies on the row or column strictly between the ship and the target
- **THEN** the target is not a valid firing target from the ship's tile

#### Scenario: A freighter part blocks the shot
- **WHEN** a placed freighter part lies on the row or column strictly between the ship and the target
- **THEN** the target is not a valid firing target from the ship's tile

#### Scenario: Unknown tiles do not block the shot
- **WHEN** the ship and the target are on the same row or column within range and the tiles strictly between them are empty or unknown
- **THEN** the shot is valid from the ship's tile

#### Scenario: Multiple blocking objects do not change the rule
- **WHEN** two or more blocking objects lie between the ship and the target on the same row or column
- **THEN** the shot is invalid from the ship's tile, the nearest blocking object being the obstruction

### Requirement: Laser beam stops at the first object
Executing a `Laser` action SHALL stop the beam at the first blocking object on its path: a mineable object is mined instead of the clicked target, and a non-mineable object (non-mineable debris, a freighter part or the station) cancels the shot with no cue, cycle or yield. The rule applies whether the object is known or still unseen; crossed fog is revealed as defined by the fog-of-war rules.

#### Scenario: Laser reveals fog along the beam
- **WHEN** a queued `Laser` fires with unseen tiles strictly between the ship and the mined tile
- **THEN** those tiles become visited (known)

#### Scenario: Cancelled shot still reveals crossed fog
- **WHEN** a queued `Laser` is cancelled by a non-mineable blocker and unseen tiles lie strictly between the ship and that blocker
- **THEN** those unseen tiles become visited while the shot produces no cue, no cycle, no yield and no fuel

#### Scenario: Fogged mineable tile in the way is mined
- **WHEN** a queued `Laser` targets a mineable tile at range 3 and the tile one step nearer the ship, though unseen, is a mineable tile
- **THEN** the nearer tile is mined (its cycle resolves and its yield is granted) and the targeted tile is unchanged

#### Scenario: Fogged non-mineable blocker cancels the shot
- **WHEN** a queued `Laser` targets a mineable tile at range 3 and an unseen non-mineable debris tile sits between the ship and the target
- **THEN** no laser cue plays, no tile takes a hit, resources are unchanged and the ship stays in place

#### Scenario: Fog reveal does not extend past a blocker
- **WHEN** an unseen non-mineable debris tile lies two tiles away on the beam and another unseen tile lies beyond it
- **THEN** only tiles up to the blocker are revealed; the tile beyond stays unseen

#### Scenario: A blocked shot at range 1 needs no reveal
- **WHEN** the ship is adjacent to a known mineable tile with no tiles between
- **THEN** the shot fires normally and no fog is revealed
