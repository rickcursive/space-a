# Spec Delta

## REMOVED Requirements

### Requirement: Corridor salvage supports a full-pace crossing
Fuel and oxygen salvage SHALL be placed along the corridor so that a ship following the corridor at the full action limit per turn reaches the station before either resource reaches zero, for any corridor length and any resource amounts. Salvage outside the corridor SHALL keep its seeded placement.

**Reason**: Reaching the station is no longer a win; the corridor guarantee now guarantees reaching the station and opening the station screen, not winning the game.

**Migration**: See the added `Corridor salvage reaches the station at full pace` requirement in this delta: the same placement rule, with the outcome stated as reaching the station (station screen shown) rather than winning.

## ADDED Requirements

### Requirement: Corridor salvage reaches the station at full pace
Fuel and oxygen salvage SHALL be placed along the corridor so that a ship following the corridor at the full action limit per turn reaches the station before either resource reaches zero, for any corridor length and any resource amounts. Salvage outside the corridor SHALL keep its seeded placement.

#### Scenario: Short corridor needs no scheduled salvage
- **WHEN** the corridor length is short enough to cross with the starting resources
- **THEN** no scheduled salvage is forced onto the corridor

#### Scenario: Long corridor is refilled on the way
- **WHEN** the corridor is longer than the starting resources can cover
- **THEN** fuel and oxygen salvage are placed on corridor tiles before each resource would reach zero, and following the corridor at full pace collects them in time

#### Scenario: Full-pace corridor crossing reaches the station
- **WHEN** a ship moves along the corridor at the full action limit per turn
- **THEN** it reaches the station before fuel or oxygen reaches zero and docks with the station screen shown

#### Scenario: Station tile is never a salvage pickup
- **WHEN** a scheduled salvage position coincides with the station tile
- **THEN** no salvage is placed there and the corridor crossing still reaches the station
