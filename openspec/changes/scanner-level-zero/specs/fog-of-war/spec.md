# Spec Delta

## MODIFIED Requirements

### Requirement: Scan reveals the surrounding ring
Executing a `Scan` action SHALL reveal a Manhattan diamond around the ship: every tile whose distance `|dx| + |dy|` from the ship is at most the scanner radius, excluding the ship's own tile, marking them visited so they stay visible permanently. The scanner radius SHALL be the scanner level plus 1: 1 at level 0 (4 tiles), 2 at level 1 (12 tiles), 3 at level 2 (24 tiles), 4 at level 3 (40 tiles) and 5 at level 4 (60 tiles).

#### Scenario: Scan reveals neighbours
- **WHEN** a `Scan` action executes while the ship is at `(x, y)` at scanner level 0
- **THEN** the four tiles with `|dx| + |dy| <= 1` around `(x, y)`, excluding `(x, y)`, become visited

#### Scenario: Higher scanner levels widen the reveal
- **WHEN** a `Scan` action executes with the scanner at level 1, 2, 3 or 4
- **THEN** the tiles with `|dx| + |dy| <= 2`, `3`, `4` or `5` respectively become visited, including the diagonal neighbours

#### Scenario: Tiles beyond the radius stay unseen
- **WHEN** a `Scan` action executes at scanner level N
- **THEN** tiles with `|dx| + |dy| > N + 1` keep their previous visibility

#### Scenario: Scanned tiles stay visible after moving away
- **WHEN** tiles were revealed by a `Scan` and the ship later moves away
- **THEN** those tiles remain visible as visited
