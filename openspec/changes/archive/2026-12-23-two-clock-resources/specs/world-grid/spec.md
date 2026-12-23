# Spec Delta

## MODIFIED Requirements

### Requirement: Corridor salvage reaches the station at full pace
Fuel and oxygen salvage SHALL be placed along the corridor so that a ship following the corridor at the full action limit per turn reaches the station before either resource reaches zero, for any corridor length and starting fuel and oxygen amounts, given that each move consumes 1 fuel and each turn consumes 1 oxygen. Salvage outside the corridor SHALL keep its seeded placement.

#### Scenario: Short corridor needs no scheduled salvage
- **WHEN** the corridor length is short enough to cross with the starting fuel and oxygen at the full action limit per turn
- **THEN** no scheduled salvage is forced onto the corridor

#### Scenario: Long corridor is refilled on the way
- **WHEN** the corridor is longer than the starting fuel and oxygen can cover
- **THEN** fuel and oxygen salvage are placed on corridor tiles before each resource would reach zero, and following the corridor at full pace collects them in time

#### Scenario: Full-pace corridor crossing reaches the station
- **WHEN** a ship moves along the corridor at the full action limit per turn
- **THEN** it reaches the station before fuel or oxygen reaches zero and docks with the station screen shown

#### Scenario: Station tile is never a salvage pickup
- **WHEN** a scheduled salvage position coincides with the station tile
- **THEN** no salvage is placed there and the corridor crossing still reaches the station
