# Spec Delta

## ADDED Requirements

### Requirement: Laser beam reveals fog
Executing a `Laser` action SHALL mark every unseen tile strictly between the ship and the first blocking object along the beam as visited, whether the shot mines a tile or is cancelled. Revealed tiles stay visible permanently like tiles revealed by `Scan`. No tile beyond the first blocking object is revealed, and the blocking object itself is revealed only if the beam's target lies on it.

#### Scenario: Laser reveals fog along the beam
- **WHEN** a queued `Laser` fires toward a tile two or more steps away and unseen tiles lie strictly between the ship and the mined tile
- **THEN** those tiles become visited (known)

#### Scenario: Cancelled shot still reveals crossed fog
- **WHEN** a queued `Laser` is cancelled by a non-mineable blocker and unseen tiles lie strictly between the ship and that blocker
- **THEN** those unseen tiles become visited

#### Scenario: Fog reveal stops at the first blocker
- **WHEN** an unseen non-mineable debris tile lies on the beam and another unseen tile lies beyond it
- **THEN** only the tiles strictly between the ship and that blocker are revealed, the blocker itself and tiles beyond it stay unseen unless already visited

#### Scenario: Adjacent shot reveals nothing
- **WHEN** the ship fires at an adjacent mineable tile with no tiles between
- **THEN** no tile becomes newly visited
