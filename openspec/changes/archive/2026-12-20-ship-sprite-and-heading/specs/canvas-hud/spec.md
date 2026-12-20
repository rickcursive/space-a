# Spec Delta

## ADDED Requirements

### Requirement: Ship sprite, heading and thrusters
The ship SHALL be drawn as a pixel-art rocket sprite with a notched silhouette, shaded hull tones, an outline and a canopy, not a flat square. The ship SHALL face the direction it is heading, starting East, turning to each move's direction and to a blocked tile on a bump, and keeping its heading on a scan. A thruster flame SHALL be drawn while the ship is thrusting (moving or bumping) and hidden when idle.

#### Scenario: Ship is drawn as a rocket
- **WHEN** the game is drawn in any state
- **THEN** the ship is a pixel-art rocket with hull shading, a canopy and an outline, distinct from the flat tile fills and from the path arrows

#### Scenario: Ship starts facing East
- **WHEN** a new game is drawn before any move
- **THEN** the ship sprite points East, toward the station

#### Scenario: Ship turns to face each move
- **WHEN** a queued move executes in some direction
- **THEN** the ship sprite faces that move direction while it tweens to the destination tile

#### Scenario: Ship faces a blocked tile on a bump
- **WHEN** a queued move bumps into a debris tile
- **THEN** the ship sprite faces the debris tile for the bump

#### Scenario: Scan keeps the heading
- **WHEN** a queued Scan executes
- **THEN** the ship keeps the heading it had before the scan

#### Scenario: Thrusters fire only while thrusting
- **WHEN** the ship is moving or bumping, versus idle, scanning, salvaging or ticking
- **THEN** the thruster flame is shown during the move and bump phases and hidden in the idle and other phases
