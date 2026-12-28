# Spec Delta

## ADDED Requirements

### Requirement: Mineable tiles encode their damage state
Mineable tiles SHALL carry a damage-state digit in the second character of the compact world tile string: `0` when the tile has never been hit, and `1`-`4` for its remaining hit count once it has been hit at least once. Non-mineable tiles SHALL keep their existing second-character meaning (rock variant, station quadrant or freighter part kind).

#### Scenario: Untouched mineable tiles encode `0`
- **WHEN** the draw payload is produced for an unhit mineable debris or ice tile
- **THEN** its tile string pair is `60` or `70` respectively, whatever its initial cycle count

#### Scenario: Hit mineable tiles encode their remaining hits
- **WHEN** the draw payload is produced for a mineable tile hit at least once that still has cycles left
- **THEN** its tile string pair is `6` or `7` followed by its remaining hit count digit `1`-`4`

#### Scenario: Mined-out tiles are empty
- **WHEN** a mineable tile's hits reach its initial cycle count
- **THEN** its tile kind code is the empty code and no damage digit is drawn
