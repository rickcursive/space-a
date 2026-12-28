# Spec Delta

## MODIFIED Requirements

### Requirement: Cockpit is revealed step by step with mining
During the tutorial the cockpit SHALL start empty (only the world is drawn). The queue bar appears after the first valid path tile is clicked; the ability slots when the laser slot step starts and stay; the SAL/TURN stats when the scrap counter is first highlighted after the first debris hit in turn 1; the O2 and fuel bars when the O2 cue starts after the first ice hit in turn 2; the Submit button only on the Submit cue or Submit step; and the full cockpit after the scan is queued.

#### Scenario: Empty cockpit before the first click
- **WHEN** the tutorial opens after the starting dialogue
- **THEN** the queue, Submit, ability slots, fuel bar, O2 bar and SAL/TURN stats are not drawn

#### Scenario: Queue bar appears on the first tile
- **WHEN** the player clicks the first highlighted tutorial tile
- **THEN** the queue bar (queue slots) is drawn and the Submit button is still hidden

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
- **THEN** the full cockpit (all controls and stats) is drawn

### Requirement: Tutorial cues blink and explain in the dialogue box with mining
A tutorial cue SHALL dim the whole screen except the relevant cockpit control, blink that control for 3 seconds, then show its explanation line in the existing dialogue box (dismissed with a click or `Space`), and return to the tutorial view. The cues are the queue bar, the O2 bar, the fuel bar, the scrap counter and the Submit button.

#### Scenario: First tile click starts the queue cue
- **WHEN** the player clicks the first highlighted tile
- **THEN** the screen dims around the queue bar, the queue bar blinks for 3 seconds and the two-line plan dialogue is shown

#### Scenario: First ice hit starts the O2 cue, then the fuel cue
- **WHEN** the first ice laser is queued in turn 2
- **THEN** the screen dims around the O2 bar, it blinks for 3 seconds and the oxygen dialogue is shown; after it closes the fuel cue plays the same way

#### Scenario: First debris hit starts the scrap cue
- **WHEN** the first debris laser is queued in turn 1
- **THEN** the screen dims around the scrap counter, it blinks for 3 seconds and the scrap dialogue is shown

#### Scenario: Full queue without scan starts the Submit cue
- **WHEN** the queue reaches N actions and the scan was not queued in this round
- **THEN** the screen dims around the Submit button, it blinks for 3 seconds and the submit dialogue is shown, after which it is enabled for a click

#### Scenario: Cue input is ignored
- **WHEN** a cue is blinking or its dialogue is shown and the player clicks a tile, HUD control or key
- **THEN** nothing changes until the cue finishes

## ADDED Requirements

### Requirement: Scripted tutorial turn 1 (mine scrap debris)
The tutorial SHALL follow a fixed script on the static starting block. Turn 1: the path step highlights `(0,-1)`; after the click the laser slot step blinks ability slot `3`; arming the laser opens the mining dialogue once, then the laser target step highlights the mineable debris at `(-1,-1)`; each arm-and-click of the debris queues one `Laser` on it (three hits total). After the first hit the scrap cue and scrap counter highlight play; after the third hit the Submit step opens.

#### Scenario: Turn 1 path highlights (0,-1)
- **WHEN** the tutorial opens after the starting dialogue
- **THEN** the highlighted tile is `(0,-1)` and clicking it queues one North and advances to the laser slot step

#### Scenario: Arming the laser opens the mining dialogue
- **WHEN** the player activates slot `3` at the laser slot step
- **THEN** the laser is armed, the mining dialogue opens in the dialogue box and the step moves to the laser target step

#### Scenario: Each debris click queues one laser hit
- **WHEN** the laser is armed on the laser target step and the player clicks the mineable debris at `(-1,-1)`
- **THEN** one `Laser` on `(-1,-1)` is appended to the queue and the laser is disarmed

#### Scenario: The first debris hit starts the scrap cue
- **WHEN** the first debris laser is queued
- **THEN** the scrap cue starts and the scrap counter is shown

#### Scenario: The third debris hit opens the Submit step
- **WHEN** three debris lasers are queued
- **THEN** the tutorial moves to the Submit step with the queue holding four actions

### Requirement: Scripted tutorial turn 2 (mine fuel ice)
Turn 2 SHALL follow the fixed script: after the first turn is submitted and finishes, the salvage path step highlights `(0,0)` then `(0,1)`; the laser is armed on the salvage target step and clicked on the ice at `(1,1)`; after the first ice hit the O2 cue and O2 bar, then the fuel cue and fuel bar, play; the second hit fills the queue and opens the Submit step.

#### Scenario: Turn 2 guides the fuel ice
- **WHEN** the first turn is submitted and finishes
- **THEN** the salvage path highlights `(0,0)` then `(0,1)`, the laser is armed on the salvage target step and clicked on the ice at `(1,1)` twice, the O2 then fuel cues and bars play after the first hit, and the Submit step opens after the second

## REMOVED Requirements

### Requirement: Scripted tutorial turn 1 (move and mine ice)
**Reason**: With tank capacity capped, three ice hits on a fresh ship no longer yield visible fuel and oxygen gains; the tutorial now mines scrap first and fuel second.
**Migration**: Use `Scripted tutorial turn 1 (mine scrap debris)` in this delta.

### Requirement: Scripted tutorial turn 2 (mine scrap debris)
**Reason**: The scripted order is swapped: scrap debris is mined in turn 1 at `(-1,-1)` and the fuel ice in turn 2 at `(1,1)`.
**Migration**: Use `Scripted tutorial turn 2 (mine fuel ice)` in this delta.
