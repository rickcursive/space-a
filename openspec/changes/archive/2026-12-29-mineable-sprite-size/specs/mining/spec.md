# Spec Delta

## REMOVED Requirements

### Requirement: Mineable tiles encode their damage state
**Reason**: The second tile-string digit is no longer `0` for a never-hit mineable tile; it is the tile's remaining hit count from the moment it is revealed.
**Migration**: Use `Mineable tiles encode their remaining hit count` in this delta.

## ADDED Requirements

### Requirement: Mineable tiles encode their remaining hit count
Mineable tiles SHALL carry their current remaining hit count (`1`-`5`) in the second character of the compact world tile string, whether or not the tile has been hit. Non-mineable tiles SHALL keep their existing second-character meaning (rock variant, station quadrant or freighter part kind).

#### Scenario: Untouched mineable tiles encode their remaining hits
- **WHEN** the draw payload is produced for an unhit mineable debris or ice tile with `n` initial cycles left (`1`-`5`)
- **THEN** its tile string pair is `6` or `7` followed by `n`, so the 3-cycle ring debris encodes `63` and the 2-cycle ring ice encodes `72`

#### Scenario: Hit mineable tiles encode their remaining hits
- **WHEN** the draw payload is produced for a mineable tile hit at least once that still has cycles left
- **THEN** its tile string pair is `6` or `7` followed by its remaining hit count digit `1`-`4`

#### Scenario: Mined-out tiles are empty
- **WHEN** a mineable tile's hits reach its initial cycle count
- **THEN** its tile kind code is the empty code and no damage digit is drawn
