# poc-scenario Specification

## Purpose

Defines the small playable scenario that proves the core loop: dock at the station before fuel or oxygen runs out.

## Requirements

### Requirement: PoC tiles
The PoC world SHALL contain only empty space, non-mineable debris, mineable debris, ice, and the station, with debris, mineable debris, ice and the station blocking ship movement.

#### Scenario: Debris blocks movement
- **WHEN** a move action would enter a debris tile
- **THEN** the ship does not enter that tile

#### Scenario: Mineable tiles block movement
- **WHEN** a move action would enter a mineable debris or ice tile
- **THEN** the ship does not enter that tile

#### Scenario: Empty space is passable
- **WHEN** a move action enters an empty tile
- **THEN** the ship moves onto it

### Requirement: Blocked moves reveal debris
When a queued move targets a debris tile, the ship SHALL stay in place and that debris tile SHALL become visible (visited) so the player sees why the move was blocked. During real-time resolution the attempt SHALL show a visible bump cue at the ship before the next action runs.

#### Scenario: Bumping into debris
- **WHEN** a move action targets a debris tile
- **THEN** the ship does not enter that tile and the debris tile becomes visible

#### Scenario: Bump is shown during resolution
- **WHEN** a queued move targets a debris tile during turn execution
- **THEN** the ship nudges toward the debris and returns, and the debris tile flashes, before the next phase begins

### Requirement: Resource depletion loses
When fuel or oxygen reaches zero after a world tick and the ship is not on the station tile, the game SHALL be lost.

#### Scenario: Fuel runs out
- **WHEN** a world tick brings fuel to zero
- **THEN** the game state becomes lost

#### Scenario: Oxygen runs out
- **WHEN** a world tick brings oxygen to zero
- **THEN** the game state becomes lost
