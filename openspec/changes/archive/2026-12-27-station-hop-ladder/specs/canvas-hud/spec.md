# Spec Delta

## ADDED Requirements

### Requirement: Ping warm/cold signal
When a `Ping` action resolves, the game SHALL flash an expanding square border on the ship three times with a short gap between flashes, and the flashes SHALL fade without changing any run state.

#### Scenario: Ping close to the station flashes hot
- **WHEN** `Ping` resolves on a tile within the hot radius of the station anchor
- **THEN** the ship flashes the `hot` colour

#### Scenario: Ping far from the station flashes cold
- **WHEN** `Ping` resolves on a tile far from the station anchor
- **THEN** the ship flashes the `cold` colour

#### Scenario: Intermediate distances use cool or warm
- **WHEN** `Ping` resolves at an intermediate distance from the station anchor
- **THEN** the ship flashes the `cool` or `warm` colour according to the distance step

#### Scenario: Three flashes separated by short gaps
- **WHEN** a `Ping` resolves
- **THEN** the expanding border is drawn three times in sequence with a short gap between each flash

#### Scenario: Flash fades and leaves the world unchanged
- **WHEN** the ping flash has played out
- **THEN** the ship and world look as before the ping and the fog, map and resources are unchanged

### Requirement: Ping border direction hint
Each ping flash SHALL draw a square border around the ship whose four edges use the reading's colour, except the single edge on the side the station lies toward (left, right, top or bottom), which SHALL use the next-hotter step colour (capped at `hot`).

#### Scenario: Station to the left highlights the left edge only
- **WHEN** `Ping` resolves while the station lies mostly to the left of the ship
- **THEN** the left border edge flashes the next-hotter step colour and the other three edges flash the reading's colour

#### Scenario: Station to the right highlights the right edge only
- **WHEN** `Ping` resolves while the station lies mostly to the right of the ship
- **THEN** the right border edge flashes the next-hotter step colour and the other three edges flash the reading's colour

#### Scenario: Station above or below highlights the top or bottom edge only
- **WHEN** `Ping` resolves while the station lies mostly above or below the ship
- **THEN** the top or bottom border edge flashes the next-hotter step colour and the other three edges flash the reading's colour

#### Scenario: Level station picks the horizontal side
- **WHEN** `Ping` resolves while the station is equally distant horizontally and vertically
- **THEN** the left edge (station to the left, or level with the ship) or right edge (station to the right) flashes the next-hotter colour
