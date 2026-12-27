# Spec Delta

## MODIFIED Requirements

### Requirement: Tutorial ends when the run ends
If the run ends (lost) while the tutorial is still active, the tutorial SHALL end and the result screen SHALL be shown without any tutorial highlight.

#### Scenario: Run loss during the tutorial
- **WHEN** a turn resolves with fuel or oxygen at zero away from the station while a tutorial step is active
- **THEN** the result screen is shown and no tutorial overlay is drawn
