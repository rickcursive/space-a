# enemy-ship Specification

## Purpose

Defines the enemy ship tile: the hostile ship sprite the level editor can place, the tile code that carries it in a manual level, and the run rules that apply to a tile holding it.

## Requirements

### Requirement: Enemy ship tile in a manual level

A manual level SHALL be able to hold an enemy ship tile: a static hostile ship drawn with the player ship sprite in inverted colours, rotated to its heading. The enemy tile SHALL carry the 2-character code `3a`-`3d` (the `3` kind followed by the rotation letter, `a` north through `d` west). In manual-level play the tile SHALL be drawn with its rotation and SHALL NOT move, mine out, or change without the player changing it.

#### Scenario: An enemy tile is drawn in manual-level play
- **WHEN** a manual level whose grid has an enemy code `3c` at a tile is started and that tile becomes known
- **THEN** the enemy ship sprite is drawn at that tile with the inverted colours and facing west

#### Scenario: Enemy code is accepted by the tile alphabet
- **WHEN** a manual level's grid holds `3a` at a tile
- **THEN** that tile is an enemy tile and the level loads without error

#### Scenario: An enemy tile never changes on its own
- **WHEN** the player submits turns in a manual level without touching an enemy tile
- **THEN** that tile still holds the enemy with its original rotation

### Requirement: Enemy ship tile blocks movement and laser

An enemy ship tile SHALL block the ship's movement and path finding like debris, and a queued laser SHALL NOT target it; the enemy tile SHALL never be mined, destroyed or cleared by the player.

#### Scenario: Ship cannot enter an enemy tile
- **WHEN** the ship is next to a known enemy tile and the player queues a move onto it
- **THEN** the move is blocked and the ship does not enter that tile

#### Scenario: Paths route around an enemy tile
- **WHEN** a path is computed between two tiles with an enemy tile between them
- **THEN** no tile of the path is the enemy tile

#### Scenario: Laser will not target an enemy tile
- **WHEN** the player queues a laser on a tile holding an enemy
- **THEN** the enemy tile is not a laser target and no hit is recorded on it
