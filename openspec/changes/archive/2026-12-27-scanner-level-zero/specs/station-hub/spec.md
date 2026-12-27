# Spec Delta

## MODIFIED Requirements

### Requirement: Station upgrade rows
The station screen SHALL show one row per upgrade track with the track name, its current level against its maximum, the effect of the next level, and a buy button showing the next level's price. Every track's level SHALL be shown 0-based. A row's buy button SHALL be disabled when the track is at its maximum level or the player holds fewer than that price in salvage parts.

#### Scenario: Upgrade row shows level and price
- **WHEN** the station screen is shown with the fuel tank at level 1 and 10 salvage parts
- **THEN** the fuel tank row shows level `1/5`, the next effect `+4 FUEL`, and an enabled buy button priced at 6 parts

#### Scenario: Scanner row shows its own level and price
- **WHEN** the station screen is shown with the scanner at its starting level and 6 salvage parts
- **THEN** the scanner row shows level `0/4`, the next effect for one more radius, and an enabled buy button priced at 5 parts

#### Scenario: Upgrade row disables when unaffordable
- **WHEN** the station screen is shown with 2 salvage parts
- **THEN** every upgrade row's buy button is disabled at its next price

#### Scenario: Upgrade row shows maximum level
- **WHEN** the action slots track has both levels and the station screen is shown
- **THEN** the action slots row shows `2/2` and its buy button is disabled

#### Scenario: Scanner row shows maximum level
- **WHEN** the scanner is at level 4 and the station screen is shown
- **THEN** the scanner row shows `4/4` and its buy button is disabled

#### Scenario: Buying from the station screen updates the row
- **WHEN** the player activates an enabled upgrade buy button
- **THEN** the track level rises by one, salvage parts decrease by the price, and the row shows the new level and next price
