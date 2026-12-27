# Spec Delta

## MODIFIED Requirements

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

## REMOVED Requirements

### Requirement: Salvage restores resources
**Reason**: Fuel and oxygen salvage tiles are removed; resources now come from mining ice.
**Migration**: Use the Laser ability on ice to gain fuel or oxygen and on mineable debris for salvage parts.
