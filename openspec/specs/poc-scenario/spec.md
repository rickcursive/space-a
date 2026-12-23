# poc-scenario Specification

## Purpose

Defines the small playable scenario that proves the core loop: dock at the station before fuel or oxygen runs out.

## Requirements

### Requirement: PoC tiles
The PoC world SHALL contain only empty space, debris, salvage, and the station, with debris blocking ship movement.

#### Scenario: Debris blocks movement
- **WHEN** a move action would enter a debris tile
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

### Requirement: Salvage restores resources
Entering a salvage tile SHALL restore the resource it carries to the ship: a fuel salvage tile restores 8 fuel and an oxygen salvage tile restores 2 oxygen. During real-time resolution the pickup SHALL show a visible cue (a floating amount matching the resource's gain and a flash on the affected HUD gauge).

#### Scenario: Fuel salvage restores fuel
- **WHEN** the ship moves onto a fuel salvage tile
- **THEN** the ship's fuel increases by 8

#### Scenario: Oxygen salvage restores oxygen
- **WHEN** the ship moves onto an oxygen salvage tile
- **THEN** the ship's oxygen increases by 2

#### Scenario: Pickup is shown during resolution
- **WHEN** a queued move enters a salvage tile during turn execution
- **THEN** the pickup cue shows the resource's gain (`+8` for fuel, `+2` for oxygen) at that tile and the affected gauge flashes before the next phase begins

### Requirement: Resource depletion loses
When fuel or oxygen reaches zero after a world tick and the ship is not on the station tile, the game SHALL be lost.

#### Scenario: Fuel runs out
- **WHEN** a world tick brings fuel to zero
- **THEN** the game state becomes lost

#### Scenario: Oxygen runs out
- **WHEN** a world tick brings oxygen to zero
- **THEN** the game state becomes lost
