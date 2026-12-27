# Spec Delta

## ADDED Requirements

### Requirement: No glide animation across unseen positions
The station glide SHALL NOT be animated through unseen positions: it SHALL only be animated over positions whose footprint has at least one visited tile. Ending the glide early SHALL NOT mark any tile visited, including the destination footprint.

#### Scenario: Glide does not animate under fog
- **WHEN** the station leaves the last visible position of its glide route
- **THEN** no further glide frames are shown for unseen positions and the station is not drawn through them

#### Scenario: Early glide end reveals nothing
- **WHEN** the glide ends early at its last visible position
- **THEN** the destination footprint and every skipped position stay unseen
