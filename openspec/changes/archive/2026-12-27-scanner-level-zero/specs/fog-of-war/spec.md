# Spec Delta

## MODIFIED Requirements

### Requirement: Scan reveals the surrounding ring
Executing a `Scan` action SHALL reveal a Manhattan diamond around the ship: every tile whose distance `|dx| + |dy|` from the ship is at most the scanner radius, excluding the ship's own tile, marking them visited so they stay visible permanently. The scanner radius SHALL be the scanner level plus 2: 2 at level 0 (12 tiles), 3 at level 1 (24 tiles), 4 at level 2 (40 tiles), 5 at level 3 (60 tiles) and 6 at level 4 (84 tiles).

#### Scenario: Scan reveals neighbours
- **WHEN** a `Scan` action executes while the ship is at `(x, y)` at scanner level 0
- **THEN** the tiles with `|dx| + |dy| <= 2` around `(x, y)`, excluding `(x, y)`, become visited, including all eight adjacent tiles

#### Scenario: Higher scanner levels widen the reveal
- **WHEN** a `Scan` action executes with the scanner at level 1, 2, 3 or 4
- **THEN** the tiles with `|dx| + |dy| <= 3`, `4`, `5` or `6` respectively become visited

#### Scenario: Tiles beyond the radius stay unseen
- **WHEN** a `Scan` action executes at scanner level N
- **THEN** tiles with `|dx| + |dy| > N + 2` keep their previous visibility

#### Scenario: Scanned tiles stay visible after moving away
- **WHEN** tiles were revealed by a `Scan` and the ship later moves away
- **THEN** those tiles remain visible as visited
