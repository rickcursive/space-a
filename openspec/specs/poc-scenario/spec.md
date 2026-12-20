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
Entering a salvage tile SHALL restore the resource it carries (fuel or oxygen) to the ship. During real-time resolution the pickup SHALL show a visible cue (floating "+2" and a flash on the affected HUD gauge).

#### Scenario: Fuel salvage restores fuel
- **WHEN** the ship moves onto a fuel salvage tile
- **THEN** the ship's fuel increases

#### Scenario: Oxygen salvage restores oxygen
- **WHEN** the ship moves onto an oxygen salvage tile
- **THEN** the ship's oxygen increases

#### Scenario: Pickup is shown during resolution
- **WHEN** a queued move enters a salvage tile during turn execution
- **THEN** the pickup cue appears at that tile and the affected gauge flashes before the next phase begins

### Requirement: Docking wins
Reaching the station tile ends the turn's resolution immediately: remaining queued actions do not execute, the world still ticks once, and the game SHALL be won, even if fuel or oxygen reached zero on that tick. During real-time resolution the remaining actions SHALL be skipped, the tick SHALL still play as the final phase, and the result SHALL be the same won state.

#### Scenario: Docking with resources remaining
- **WHEN** a turn resolves with the ship on the station tile and fuel > 0 and oxygen > 0
- **THEN** the game state becomes won

#### Scenario: Docking on the tick resources run out
- **WHEN** a turn resolves with the ship on the station tile and the tick brings fuel or oxygen to zero
- **THEN** the game state becomes won, not lost

#### Scenario: Queue stops at the station
- **WHEN** a queued action moves the ship onto the station tile with further actions still queued
- **THEN** the remaining actions do not execute, the ship stays on the station, and the game state becomes won

#### Scenario: Station stop during real-time resolution
- **WHEN** the ship moves onto the station tile mid-queue during turn execution
- **THEN** the remaining actions are skipped, the tick phase still runs once, and the game ends won

### Requirement: Resource depletion loses
When fuel or oxygen reaches zero after a world tick and the ship is not on the station tile, the game SHALL be lost.

#### Scenario: Fuel runs out
- **WHEN** a world tick brings fuel to zero
- **THEN** the game state becomes lost

#### Scenario: Oxygen runs out
- **WHEN** a world tick brings oxygen to zero
- **THEN** the game state becomes lost
