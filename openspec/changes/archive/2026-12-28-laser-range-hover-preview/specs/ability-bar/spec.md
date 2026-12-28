## MODIFIED Requirements

### Requirement: Armed and queued ability markers
While an ability is armed and the hovered tile is within the reduced budget, the preview SHALL show the dim path arrows from the queue end to that tile together with the armed ability's marker on that tile; when the hovered tile is the queue end, only the marker SHALL be shown. For a `Laser` armed with no hovered ability target, this applies only to a known mineable tile that can be committed (a firing tile within laser range reachable within the reduced budget): it SHALL show the dim arrows to that firing tile together with the laser marker on the mineable tile, or only the marker when the queue end is already within laser range. Any other hovered tile SHALL show neither the laser marker nor hover path arrows while Laser is armed. Committed ability actions SHALL be drawn as their marker on the tile where they execute, in the bright committed style.

#### Scenario: Hovering a reachable tile shows the ability marker
- **WHEN** Scan is armed and the player hovers a tile reachable within the reduced budget
- **THEN** the preview shows the dim path arrows to that tile and the scan marker on that tile

#### Scenario: Hovering the queue end shows only the marker
- **WHEN** Scan is armed and the player hovers the queue-end tile
- **THEN** the scan marker is shown on the queue-end tile with no path arrows

#### Scenario: Hovering a committable mineable tile with Laser armed shows the path and marker
- **WHEN** Laser is armed and the player hovers a known mineable tile with a firing tile within laser range reachable within the reduced budget
- **THEN** the preview shows the dim path arrows to the firing tile and the laser marker on the mineable tile, and no arrow enters the mineable tile itself

#### Scenario: Hovering an uncommittable tile with Laser armed shows nothing
- **WHEN** Laser is armed and the player hovers a tile that is not a known mineable tile with a reachable firing tile within laser range
- **THEN** no laser marker and no hover path arrows are shown

#### Scenario: Committed scan is marked where it runs
- **WHEN** the queue holds `[East, Scan, East]`
- **THEN** the scan marker is drawn on the tile one step east of the ship, the tile where the scan executes, and not on the final tile
