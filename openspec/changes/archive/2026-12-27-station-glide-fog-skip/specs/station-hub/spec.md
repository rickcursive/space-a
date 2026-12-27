# Spec Delta

## ADDED Requirements

### Requirement: Station glide animates only visible positions
A station glide position SHALL be visible when any of the four tiles of the station footprint at that position is visited. The glide SHALL animate only through the visible part of its route, ending when the station would leave the last visible position.

#### Scenario: Glide ends at the last visible position
- **WHEN** the station glides along a route whose positions become unseen after the last visible one
- **THEN** the station animates up to that last visible position, dwells there for its normal beat, and the glide ends with the station settled on its destination anchor while the remaining route is not animated

#### Scenario: Visible through fog to visible then fog plays to the later visible position
- **WHEN** the glide route is visible, then unseen, then visible again, then unseen
- **THEN** the glide plays through the later visible stretch and ends after leaving its last visible position, not at the first fog stretch

#### Scenario: Fully visible route plays in full
- **WHEN** every position on the glide route is visible
- **THEN** the glide plays its full length with the same duration as before

#### Scenario: Unseen start route ends after the first beat
- **WHEN** no position on the glide route beyond the station's starting position is visible
- **THEN** the glide ends after the station's first beat at the start position

### Requirement: Skipping unseen glide steps keeps the run state
Ending the glide early SHALL NOT change the destination anchor, the cleared footprint, fog knowledge, saves, input freezing or resource and tick costs.

#### Scenario: Skipping unseen steps keeps the run state
- **WHEN** the glide ends early because of fog
- **THEN** the destination anchor, cleared footprint, fog knowledge and resources are the same as for a full glide, and input is unfrozen
