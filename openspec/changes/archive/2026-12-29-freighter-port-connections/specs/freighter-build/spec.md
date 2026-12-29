# Spec Delta

## ADDED Requirements

### Requirement: Freighter part kinds expose connection ports
Each freighter part kind SHALL expose connection ports on fixed sides of its unrotated (north) sprite: Hull and Cargo on all four sides; Cockpit on east, west and south; Engine on north, east and west. Rotating the part by 90-degree steps SHALL turn its ports with it, so the screen sides that connect are the rotated port sides.

#### Scenario: Port sides at north rotation
- **WHEN** parts are placed with north rotation
- **THEN** a Hull or Cargo part connects on north, east, south and west, a Cockpit part connects on east, west and south and has no port on north, and an Engine part connects on north, east and west and has no port on south

#### Scenario: Rotation turns the ports
- **WHEN** a Cockpit part is placed with east rotation
- **THEN** its ports lie on the screen sides the north-rotation ports turn to: south, north and west, and the closed nose face lies on east

#### Scenario: Ports are mirrored by the renderer
- **WHEN** the world or the hover preview draws a part
- **THEN** the connected seam sides drawn match the ports the placement rule used for that part kind and rotation

## MODIFIED Requirements

### Requirement: Placement enforces the adjacency graph check
The first freighter part of a run SHALL be placeable on any tile that otherwise satisfies the placement rules. Every later freighter part SHALL be placed only on a tile orthogonally adjacent to an already placed freighter part with a mutual port on the shared edge. Every already placed orthogonal neighbour of the target tile SHALL form a mutual port seam with the new part; a target tile with any closed shared edge SHALL be rejected.

#### Scenario: First part can go anywhere known
- **WHEN** the run has no freighter parts yet, build mode is active and the player taps any known non-station non-ship tile
- **THEN** the part is placed there regardless of rotation

#### Scenario: Later part requires an adjacent freighter tile
- **WHEN** the freighter already has a part and the player taps a known tile that is not orthogonally adjacent to any freighter part
- **THEN** the placement is rejected and no scrap is deducted

#### Scenario: Adjacent part is accepted
- **WHEN** the freighter already has a part and the player taps a known tile orthogonally adjacent to an existing freighter part whose facing side has a port, with the armed part rotated so its facing side has a port too
- **THEN** the part is placed and the freighter grows by one tile

#### Scenario: Closed side rejects placement
- **WHEN** the player taps a tile adjacent to a placed part where the neighbour's facing side is closed (a Cockpit nose or an Engine exhaust) or the armed part has no port on the side facing that neighbour
- **THEN** the placement is rejected, no scrap is deducted and the hover preview shows the tile as not placeable

#### Scenario: Every shared edge must connect
- **WHEN** the tapped tile touches more than one placed part and one of those neighbours has no mutual port seam with the armed part
- **THEN** the placement is rejected and no scrap is deducted

#### Scenario: Placement is accepted when all shared edges connect
- **WHEN** the tapped tile touches more than one placed part and every neighbour forms a mutual port seam with the armed part at the build rotation
- **THEN** the part is placed

### Requirement: Connecting freighter parts fuse into one hull
A freighter part sprite SHALL adapt to its orthogonal neighbours at draw time only where both parts have a port on the shared screen side: on a mutual port seam the rounded rim SHALL be stretched past the seam by sampling the sprite interior out to the tile edge, and every side without a mutual port seam SHALL keep the rim. Merged seams SHALL keep a subtle panel bevel. The hover preview SHALL use the same port-aware drawing.

#### Scenario: Isolated part keeps its rounded outline
- **WHEN** a freighter part has no freighter part on any orthogonal neighbour
- **THEN** it is drawn with the rounded outline on all four sides

#### Scenario: Adjacent parts fuse on the shared side
- **WHEN** two freighter parts are orthogonally adjacent and both have a port on the shared screen side
- **THEN** both sprites extend past the shared tile edge with no gap, rim or outline between them, and the shared seam shows a light/dark bevel

#### Scenario: Closed side does not fuse
- **WHEN** two freighter parts are orthogonally adjacent and either part has no port on the shared screen side
- **THEN** both sprites keep their rounded rim on that side and no bevel is drawn there

#### Scenario: Rotated parts fuse on their rotated sides
- **WHEN** a Cockpit or Engine part is rotated and its port faces an adjacent part's port
- **THEN** the fusion appears on that screen side of the rotated sprite, not on an unrotated side

#### Scenario: Hover preview shows the fused seam
- **WHEN** build mode is active, a part kind is armed, and the player hovers a placeable tile orthogonally adjacent to a placed part whose facing port matches the preview's port
- **THEN** the preview sprite extends past the shared side like the placed part next to it

