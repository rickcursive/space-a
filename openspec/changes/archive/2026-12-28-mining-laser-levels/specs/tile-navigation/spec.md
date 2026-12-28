# Spec Delta

## MODIFIED Requirements

### Requirement: Reachable outline closes around obstacles
While interactive mode is on, the reachable outline SHALL be the boundary of the region formed by the reachable tiles together with every known mineable tile that can be mined with the remaining slots (a tile within laser range of it reachable within the remaining movement budget plus one slot for `Laser`). Known blocked tiles that take no action (debris rocks) SHALL NOT join the outline region, even when connected to each other or to the reachable tiles. Only the outer face of that region SHALL be outlined: a tile outside the region but enclosed by it joins the outline region for boundary computation and SHALL NOT receive an outline of its own or cut a hole in the surface. An edge SHALL be drawn on each side of a tile in the (filled) region whose orthogonal neighbour is outside it, so the line runs along the outer face of the region and along the face of any obstacle that borders open space. The outline SHALL be drawn as grid-aligned segments.

#### Scenario: Outline closes onto a rock
- **WHEN** interactive mode is on and a known rock lies next to a reachable tile at the outer face of the reachable region
- **THEN** the outline edge between that reachable tile and the rock is drawn, so the contour is closed at the rock

#### Scenario: Whole connected rock cluster joins the outline
- **WHEN** a connected cluster of known debris rock tiles touches the outer face of the reachable region
- **THEN** the outline runs along the cluster face next to the reachable tiles only, with no line drawn on the cluster's outer face and no rock tile inside the contour

#### Scenario: Enclosed rock inside the surface draws no inner contour
- **WHEN** a known rock lies inside the reachable region, with reachable tiles on all four sides
- **THEN** the rock is treated as part of the surface and no outline edge is drawn on any of its sides

#### Scenario: Unreachable tiles behind a rock are cut out
- **WHEN** tiles behind a known obstacle cannot be reached within the remaining slots
- **THEN** the outline closes around the obstacle so those tiles lie outside it, not highlighted as reachable

### Requirement: Clicking a reachable mineable tile queues path and mining
Clicking or tapping a known mineable tile while interactive mode is on and no ability is armed SHALL append the shortest cardinal path from the queue end to a tile within laser range of the mineable tile followed by `Laser` targeting that tile, never exceeding the action limit N, and SHALL resolve as ordinary queue actions. Laser range SHALL be the Manhattan diamond of radius `1 + laser level` around the ship. A mineable tile with no tile within laser range reachable within the remaining slots minus one SHALL NOT be committable this way.

#### Scenario: Clicking a distant mineable tile queues path plus laser
- **WHEN** no ability is armed and the player clicks a known mineable tile whose firing tile is reachable within the remaining slots minus one
- **THEN** the path moves to that firing tile followed by `Laser` on the mineable tile are appended to the queue

#### Scenario: Clicking an adjacent mineable tile queues only laser
- **WHEN** no ability is armed and the player clicks a known mineable tile adjacent to the queue end with a free action slot
- **THEN** only `Laser` on that mineable tile is appended to the queue

#### Scenario: Out-of-range mineable tile is not committable
- **WHEN** no ability is armed and the player clicks a known mineable tile with no tile within laser range reachable within the remaining slots minus one
- **THEN** no path or action is appended and the queue is unchanged

### Requirement: Reachable mineable tiles stay inside the outline
While interactive mode is on, a known mineable tile that can be mined with the remaining slots (a tile within laser range of it reachable within the remaining movement budget plus one slot for `Laser`) SHALL stay inside the reachable outline instead of being cut out like an obstacle. A known mineable tile with no such firing tile SHALL be cut out like any other obstacle.

#### Scenario: Mineable tile in range stays highlighted
- **WHEN** interactive mode is on and a known mineable tile has a tile within laser range reachable within the remaining slots minus one
- **THEN** that mineable tile is inside the reachable outline instead of being cut out

#### Scenario: Mineable tile out of range is cut out like an obstacle
- **WHEN** interactive mode is on and a known mineable tile has no tile within laser range reachable within the remaining slots minus one
- **THEN** the outline treats it as an obstacle and cuts it out
