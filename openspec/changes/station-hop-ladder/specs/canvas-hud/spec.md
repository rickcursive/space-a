# Spec Delta

## ADDED Requirements

### Requirement: Ping warm/cold signal
When a `Ping` action resolves, the game SHALL show a brief warm/cold colour flash on the ship, classified from the station's distance into four steps, and the flash SHALL fade without changing any run state.

#### Scenario: Ping close to the station flashes hot
- **WHEN** `Ping` resolves on a tile within the hot radius of the station anchor
- **THEN** the ship flashes the `hot` colour

#### Scenario: Ping far from the station flashes cold
- **WHEN** `Ping` resolves on a tile far from the station anchor
- **THEN** the ship flashes the `cold` colour

#### Scenario: Intermediate distances use cool or warm
- **WHEN** `Ping` resolves at an intermediate distance from the station anchor
- **THEN** the ship flashes the `cool` or `warm` colour according to the distance step

#### Scenario: Flash fades and leaves the world unchanged
- **WHEN** the ping flash has played out
- **THEN** the ship and world look as before the ping and the fog, map and resources are unchanged
