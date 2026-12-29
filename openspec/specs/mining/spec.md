# mining Specification

## Purpose

Defines the mining laser ability and the mineable world tile kinds it harvests: mineable debris and ice, their deterministic hit cycles, their depleting yields, and their disappearance once exhausted.

## Requirements

### Requirement: Mineable tile kinds
The world SHALL contain two mineable blocking tile kinds in addition to non-mineable debris: mineable debris and ice. Both block ship movement and SHALL be visually distinct from empty space, non-mineable debris, the station and path overlays. Neither is ever a fuel or oxygen salvage tile.

#### Scenario: Mineable debris blocks movement
- **WHEN** a move action targets a mineable debris tile
- **THEN** the ship does not enter that tile and the blocked-move rule applies

#### Scenario: Ice blocks movement
- **WHEN** a move action targets an ice tile
- **THEN** the ship does not enter that tile and the blocked-move rule applies

#### Scenario: Mineable tiles are distinguishable
- **WHEN** a mineable debris tile, an ice tile and a non-mineable debris tile are revealed on the canvas
- **THEN** each is drawn with a distinct sprite and silhouette, and none is drawn as a salvage pickup

### Requirement: Laser ability in slot 3
Ability slot `3` SHALL hold the `Laser` ability and show its icon. Arming, disarming, the reserved action slot, the reduced movement budget, the marker preview and the `3` keyboard shortcut SHALL behave as for `Scan` and `Ping`. Executing `Laser` SHALL cost no fuel and SHALL NOT move the ship.

#### Scenario: Slot 3 holds Laser
- **WHEN** the cockpit is drawn during play
- **THEN** slot `3` shows the Laser icon and activating it arms or disarms Laser like the Scan slot does for Scan

#### Scenario: Arming Laser reserves an action slot
- **WHEN** the queue holds `k` actions, `N` is the action limit, and the player arms Laser
- **THEN** highlighted tiles are those reachable in at most `N - k - 1` cardinal moves from the end of the queue

#### Scenario: Laser costs no fuel
- **WHEN** a queued Laser action executes
- **THEN** fuel is unchanged

#### Scenario: Laser leaves the ship in place
- **WHEN** a queued Laser action executes
- **THEN** the ship stays on the tile it fired from

#### Scenario: Digit key 3 arms Laser
- **WHEN** the game is playing and the player presses `3`
- **THEN** the Laser slot is activated and Laser is armed or disarmed as a click would do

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

### Requirement: Laser yields from mineable tiles
A mineable debris hit SHALL grant scrap by hit index: hits 1-2 give exactly 1 scrap, later hits 1 with 50% chance, the exhausting hit 1 extra. An ice hit SHALL grant 1 oxygen always, 4 fuel on hits 1-2 and 1-4 on later hits, plus 1 scrap on the exhausting hit. Non-mineable debris yields nothing. Outcomes SHALL be deterministic per seed, coordinate and hit index. Ring debris `(-1,-1)` and ring ice `(1,1)` follow these rules.

#### Scenario: Mineable debris first two hits grant a scrap
- **WHEN** a laser hit is the first or the second hit on a mineable debris tile
- **THEN** scrap increases by 1 and no fuel or oxygen changes

#### Scenario: Mineable debris later hits roll for a scrap
- **WHEN** a laser hit is the third or a later hit on a mineable debris tile
- **THEN** scrap increases by 1 or stays unchanged, deterministically from the seed, the tile coordinate and the hit index

#### Scenario: Exhausting a mineable debris tile grants a scrap
- **WHEN** a laser hit brings a mineable debris tile's remaining cycles to zero
- **THEN** that hit increases scrap by 1 in addition to its own roll (so up to 2 scrap on one hit)

#### Scenario: Non-exhausting later debris hits grant no extra scrap
- **WHEN** a laser hit is a later hit on a mineable debris tile and leaves at least one cycle
- **THEN** scrap only changes by that hit's roll (0 or 1)

#### Scenario: Mineable debris yields a part
- **WHEN** a laser hit on a mineable debris tile rolls its part outcome
- **THEN** scrap increases by 1 and no fuel or oxygen changes

#### Scenario: Mineable debris whiffs
- **WHEN** a laser hit on a mineable debris tile rolls its empty outcome
- **THEN** scrap, fuel and oxygen are unchanged

#### Scenario: Ice yields oxygen
- **WHEN** a laser hit is the first or the second hit on an ice tile
- **THEN** oxygen increases by 1 and fuel increases by 4

#### Scenario: Ice yields fuel
- **WHEN** a laser hit is the third or a later hit on an ice tile
- **THEN** fuel increases by a deterministic amount between 1 and 4 and oxygen increases by 1

#### Scenario: Ice never yields nothing
- **WHEN** any laser hit resolves on an ice tile
- **THEN** fuel increases by at least 1 and oxygen increases by 1

#### Scenario: Exhausting an ice tile yields a scrap
- **WHEN** a laser hit brings an ice tile's remaining cycles to zero
- **THEN** that hit also increases scrap by 1, in addition to its oxygen and fuel

#### Scenario: Non-exhausting ice hits yield no scrap
- **WHEN** a laser hit leaves at least one cycle on an ice tile
- **THEN** scrap is unchanged

#### Scenario: Non-mineable debris yields nothing
- **WHEN** a laser hit targets a non-mineable debris tile
- **THEN** scrap, fuel and oxygen are unchanged and the tile remains

#### Scenario: The same seed and hits give the same yields
- **WHEN** two runs with the same seed mine the same tile on the same hit indices
- **THEN** each hit yields the same scrap, fuel and oxygen amounts in both runs

#### Scenario: The tutorial debris is scripted
- **WHEN** the ring mineable debris at `(-1,-1)` is hit on its first two hits
- **THEN** each grants 1 scrap for any seed, and its third, exhausting hit grants 1 scrap plus its later-hit roll (1 to 2 scrap, deterministic from the seed)

#### Scenario: The tutorial ice is scripted
- **WHEN** the ring ice at `(1,1)` is hit on its first and second hits
- **THEN** each yields 1 oxygen and 4 fuel for any seed, and the second, exhausting hit also grants 1 scrap

### Requirement: Mineable tiles have finite hit cycles
Each mineable tile SHALL have an initial hit-cycle count derived deterministically from the world seed and the tile coordinate, between 2 and 5 for both mineable debris and ice. The tutorial ring debris at `(-1,-1)` SHALL have 3 cycles and the ring ice at `(1,1)` SHALL have 2 cycles. Every laser hit reduces the count by one; at zero the tile becomes empty space and no longer blocks movement or can be mined.

#### Scenario: A whiff still consumes a cycle
- **WHEN** a laser hit on a mineable tile yields nothing
- **THEN** its remaining cycle count decreases by one

#### Scenario: Exhausted tile becomes empty
- **WHEN** a mineable tile's remaining cycle count reaches zero
- **THEN** the tile resolves to empty space, stops blocking movement and can no longer be targeted by Laser

#### Scenario: Ice tiles have 2 to 5 cycles
- **WHEN** an ice tile is generated from any seed
- **THEN** its initial cycle count is between 2 and 5

#### Scenario: Mineable debris tiles have 2 to 5 cycles
- **WHEN** a mineable debris tile is generated from any seed
- **THEN** its initial cycle count is between 2 and 5

#### Scenario: Cycles are seed-deterministic
- **WHEN** two worlds are generated with the same seed
- **THEN** every tile has the same initial cycle count in both worlds

#### Scenario: Exhausting a tile opens a path
- **WHEN** a mineable tile between two passable tiles is exhausted and the player selects the tile beyond it
- **THEN** the path may pass through the now-empty tile

### Requirement: Mining feedback on the canvas
Executing `Laser` SHALL show a visible cue at the targeted tile for its phase: a laser beam or spark on the tile, and a floating gain for each resource the hit yields, or a no-yield cue when it does not.

#### Scenario: Mining hit shows a cue
- **WHEN** a queued Laser action yields a part, or an ice hit yields oxygen and fuel (plus a part on the exhausting hit)
- **THEN** a laser cue plays on the targeted tile and a floating `+<amount>` gain appears in each yielded resource's colour, floating each resource whose amount is above zero (so an exhausting ice hit floats fuel, oxygen above zero and `+1` scrap)

#### Scenario: Mining whiff shows a cue
- **WHEN** a queued Laser action yields nothing
- **THEN** a laser cue plays on the targeted tile and no floating gain is shown

#### Scenario: Mineable tile shows its remaining cycles
- **WHEN** a mineable tile is revealed on the canvas
- **THEN** its drawn state reflects its remaining cycle count so a nearly exhausted tile reads differently from a fresh one

### Requirement: Mineable tiles encode their remaining hit count
Mineable tiles SHALL carry their current remaining hit count (`1`-`5`) in the second character of the compact world tile string, whether or not the tile has been hit. Non-mineable tiles SHALL keep their existing second-character meaning (rock variant, station quadrant or freighter part kind).

#### Scenario: Untouched mineable tiles encode their remaining hits
- **WHEN** the draw payload is produced for an unhit mineable debris or ice tile with `n` initial cycles left (`1`-`5`)
- **THEN** its tile string pair is `6` or `7` followed by `n`, so the 3-cycle ring debris encodes `63` and the 2-cycle ring ice encodes `72`

#### Scenario: Hit mineable tiles encode their remaining hits
- **WHEN** the draw payload is produced for a mineable tile hit at least once that still has cycles left
- **THEN** its tile string pair is `6` or `7` followed by its remaining hit count digit `1`-`4`

#### Scenario: Mined-out tiles are empty
- **WHEN** a mineable tile's hits reach its initial cycle count
- **THEN** its tile kind code is the empty code and no damage digit is drawn

### Requirement: Ice yields respect tank capacity
A laser hit on ice SHALL add only as much fuel and oxygen as the remaining room in each tank, reporting the amount actually added in the floating gain, the pickup log entry and the flying sprite. A resource with no room left in its tank SHALL NOT be logged or floated for that hit, while the hit still consumes a cycle and its exhaustion scrap still applies.

#### Scenario: Ice hit at full tank logs and floats no resource
- **WHEN** a laser hit on ice occurs while fuel and oxygen are both at their maximum
- **THEN** neither tank changes, no fuel or oxygen gain is logged or floated, and the tile still takes the hit and any exhaustion scrap

#### Scenario: Partial room caps the logged amount
- **WHEN** a laser hit on ice rolls 4 fuel while fuel is 2 below its maximum
- **THEN** fuel increases by 2, the floating gain shows `+2` in the fuel colour and the pickup log entry shows the fuel icon followed by `+2`

#### Scenario: Only the resource with room is reported
- **WHEN** a laser hit on ice has room for oxygen but fuel is at its maximum
- **THEN** the fuel entry is omitted and the oxygen entry shows the amount added
