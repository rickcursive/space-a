# Spec Delta

## MODIFIED Requirements

### Requirement: Cockpit is revealed step by step with mining
During the tutorial the cockpit SHALL start empty (only the world is drawn). The queue bar appears after the first valid path tile is clicked; the ability slots when the laser slot step starts and stay; the SAL/TURN stats when the scrap counter is first highlighted after the first debris hit in turn 1; the O2 and fuel bars when the O2 cue starts after the first ice hit in turn 2; the Submit button only on the Submit cue or Submit step; and the full cockpit, including the two cockpit tabs, after the scan is queued. While the tutorial runs the wrench tab SHALL be drawn dimmed and activating it SHALL NOT enter build mode.

#### Scenario: Empty cockpit before the first click
- **WHEN** the tutorial opens after the starting dialogue
- **THEN** the queue, Submit, ability slots, fuel bar, O2 bar, SAL/TURN stats and cockpit tabs are not drawn

#### Scenario: Queue bar appears on the first tile
- **WHEN** the player clicks the first highlighted tutorial tile
- **THEN** the queue bar (queue slots) is drawn and the Submit button and cockpit tabs are still hidden

#### Scenario: Ability slots appear with the laser slot step
- **WHEN** the first turn's queue fills and the tutorial moves to the laser slot step
- **THEN** the ability slots are drawn with the laser slot blinking, never during the preceding turn execution

#### Scenario: Resource bars appear on the first ice hit
- **WHEN** the first ice laser is queued in turn 2 and the O2 cue starts
- **THEN** the O2 and fuel bars are drawn alongside the queue bar

#### Scenario: Scrap counter appears on the first debris hit
- **WHEN** the first debris laser is queued in turn 1
- **THEN** the SAL/TURN stats are drawn and the scrap counter blinks

#### Scenario: Full cockpit after the scan
- **WHEN** the player queues the Scan action
- **THEN** the full cockpit (all controls, stats and the two cockpit tabs) is drawn, with the wrench tab dimmed and inert

#### Scenario: Cockpit tabs appear with the full cockpit
- **WHEN** the tutorial reaches the full-cockpit step after the scan is queued
- **THEN** the two cockpit tabs are drawn and the wrench tab is dimmed and activating it does not enter build mode
