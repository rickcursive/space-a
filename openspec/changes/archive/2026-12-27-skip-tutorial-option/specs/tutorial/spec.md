# Spec Delta

## MODIFIED Requirements

### Requirement: Tutorial opens after the starting dialogue
Every new run started from `START` or `PLAY AGAIN` SHALL run the tutorial once the starting dialogue is dismissed, when the tutorial preference is enabled. When the tutorial preference is disabled, dismissing the starting dialogue SHALL leave the tutorial inactive: the full cockpit is shown and no tutorial highlight, cue or input gating is active, and the run plays normally from its first turn. While the starting dialogue is active the tutorial SHALL NOT show highlights or cockpit controls. The tutorial SHALL NOT be active on the title, help or result screens, and SHALL replay on every new run when the preference is enabled.

#### Scenario: Tutorial starts after the dialogue closes
- **WHEN** the tutorial preference is enabled and the player dismisses the last starting dialogue line of a new run
- **THEN** the tutorial begins at its path step with the next guided tile highlighted and the cockpit empty

#### Scenario: Tutorial is skipped when the preference is disabled
- **WHEN** the tutorial preference is disabled and the player dismisses the last starting dialogue line of a new run
- **THEN** no tutorial step, cue or highlight is shown, the full cockpit is drawn, and the player can queue, undo, use abilities and submit normally

#### Scenario: Tutorial is hidden during the dialogue
- **WHEN** the starting dialogue is active on a new run
- **THEN** no tutorial highlight or tooltip is drawn

#### Scenario: Tutorial replays on play again
- **WHEN** the tutorial preference is enabled, the player finishes a run with the tutorial completed and activates `PLAY AGAIN`
- **THEN** the new run opens with the starting dialogue and then the tutorial from its first step again

#### Scenario: No tutorial outside a run
- **WHEN** the title, how-to-play or result screen is shown
- **THEN** no tutorial highlight is drawn and the full cockpit is shown
