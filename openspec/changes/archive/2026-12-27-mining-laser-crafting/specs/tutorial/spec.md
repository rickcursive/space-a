# Spec Delta

## MODIFIED Requirements

### Requirement: Scan is offered in the same round when it fits
When the ring mineable tiles are queued and some unseen tile's path plus Scan fills the queue to all N actions (using the armed Scan's reduced move budget), the tutorial SHALL move to the Scan slot step in the same round. Otherwise the tutorial SHALL keep filling the queue with moves towards unseen tiles and submit the turn, offering the Scan slot step in the next round.

#### Scenario: Scan fits in the same round
- **WHEN** the ring mineable tiles are queued and at least one unseen tile is reachable whose path plus Scan fills the queue to N actions
- **THEN** the tutorial moves to the Scan slot step before the turn is submitted

#### Scenario: Scan waits for the next round
- **WHEN** the ring mineable tiles are queued and no unseen tile's path plus Scan fills the queue to N actions
- **THEN** the tutorial fills the remaining actions with guided moves (inside the known cluster before the first Scan) and submits; after the turn it moves to the Scan slot step

## ADDED Requirements

### Requirement: Scripted tutorial turn 1 (move and mine ice)
The tutorial SHALL follow a fixed script on the static starting block. Turn 1: the path step highlights `(0,-1)`; after the click the laser slot step blinks ability slot `3`; arming the laser opens the mining dialogue once, then the laser target step highlights the ice at `(-1,-1)`; each arm-and-click of the ice queues one `Laser` on it (three hits total). After the first hit the O2 cue and bar, then the fuel cue and bar, play; after the third hit the Submit step opens.

#### Scenario: Turn 1 path highlights (0,-1)
- **WHEN** the tutorial opens after the starting dialogue
- **THEN** the highlighted tile is `(0,-1)` and clicking it queues one North and advances to the laser slot step

#### Scenario: Arming the laser opens the mining dialogue
- **WHEN** the player activates slot `3` at the laser slot step
- **THEN** the laser is armed, the mining dialogue opens in the dialogue box and the step moves to the laser target step

#### Scenario: Each ice click queues one laser hit
- **WHEN** the laser is armed on the laser target step and the player clicks the ice at `(-1,-1)`
- **THEN** one `Laser` on `(-1,-1)` is appended to the queue and the laser is disarmed

#### Scenario: The first ice hit starts the O2 and fuel cues
- **WHEN** the first ice laser is queued
- **THEN** the O2 cue starts, then the fuel cue, and the O2 and fuel bars are shown

#### Scenario: The third ice hit opens the Submit step
- **WHEN** three ice lasers are queued
- **THEN** the tutorial moves to the Submit step with the queue holding four actions

### Requirement: Scripted tutorial turn 2 (mine scrap debris)
Turn 2 SHALL follow the fixed script: after the first turn is submitted and finishes, the salvage path step highlights `(0,0)` then `(0,1)`; the laser is armed on the salvage target step and clicked on the mineable debris at `(1,1)`; after the first debris hit the scrap cue and scrap counter highlight play, then the second hit fills the queue and opens the Submit step.

#### Scenario: Turn 2 guides the salvage debris
- **WHEN** the first turn is submitted and finishes
- **THEN** the salvage path highlights `(0,0)` then `(0,1)`, the laser is armed on the salvage target step and clicked on the mineable debris at `(1,1)` twice, the scrap cue and scrap counter highlight play after the first hit, and the Submit step opens after the second

### Requirement: Scripted tutorial turn 3 (scan and finish)
Turn 3 SHALL follow the fixed script: after the second turn is submitted and finishes, the Scan slot blinks; arming Scan opens the scan dialogue at once and the scan target step highlights eligible unseen tiles; selecting one fills the queue and moves to the Submit step, and submitting ends the tutorial.

#### Scenario: Turn 3 scans and ends the tutorial
- **WHEN** the second turn is submitted and finishes
- **THEN** the Scan slot blinks, arming Scan opens the scan dialogue and the scan target step, selecting a highlighted tile queues the scan and fills the queue, and submitting ends the tutorial

### Requirement: Cockpit is revealed step by step with mining
During the tutorial the cockpit SHALL start empty (only the world is drawn). The queue bar appears after the first valid path tile is clicked; the ability slots when the laser slot step starts and stay; the O2 and fuel bars when the O2 cue starts after the first ice laser; the Submit button only on the Submit cue or Submit step; the SAL/TURN stats when the scrap counter is first highlighted after the first debris hit; and the full cockpit after the scan is queued.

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
- **WHEN** the first ice laser is queued and the O2 cue starts
- **THEN** the O2 and fuel bars are drawn alongside the queue bar

#### Scenario: Scrap counter appears on the first debris hit
- **WHEN** the first debris laser is queued
- **THEN** the SAL/TURN stats are drawn and the scrap counter blinks

#### Scenario: Full cockpit after the scan
- **WHEN** the player queues the Scan action
- **THEN** the full cockpit (all controls and stats) is drawn

### Requirement: Path step highlights the next scripted tile
The path step (and the salvage path step) SHALL highlight one tile at a time with a blinking border: the next tile of the fixed tutorial script. Only clicking the highlighted tile SHALL be accepted, and it SHALL queue one move along the script.

#### Scenario: First tile starts the scripted route
- **WHEN** the tutorial begins on a new run
- **THEN** the highlighted tile is `(0,-1)` and clicking it queues one move

#### Scenario: Salvage path continues south
- **WHEN** the salvage path step is shown with the ship at `(0,-1)` and an empty queue
- **THEN** the highlighted tile is `(0,0)`, then `(0,1)` after it is queued

#### Scenario: Only the highlighted tile is accepted
- **WHEN** the path step is shown and the player clicks any other tile, the laser slot or Submit
- **THEN** nothing changes and the tutorial stays on the path step

#### Scenario: The guided tile border blinks
- **WHEN** the path step is shown and frames advance
- **THEN** the highlighted tile's border alternates between visible and hidden over time

### Requirement: Tutorial cues blink and explain in the dialogue box with mining
A tutorial cue SHALL dim the whole screen except the relevant cockpit control, blink that control for 3 seconds, then show its explanation line in the existing dialogue box (dismissed with a click or `Space`), and return to the tutorial view. The cues are the queue bar, the O2 bar, the fuel bar, the scrap counter and the Submit button.

#### Scenario: First tile click starts the queue cue
- **WHEN** the player clicks the first highlighted tile
- **THEN** the screen dims around the queue bar, the queue bar blinks for 3 seconds and the two-line plan dialogue is shown

#### Scenario: First ice hit starts the O2 cue, then the fuel cue
- **WHEN** the first ice laser is queued
- **THEN** the screen dims around the O2 bar, it blinks for 3 seconds and the oxygen dialogue is shown; after it closes the fuel cue plays the same way

#### Scenario: First debris hit starts the scrap cue
- **WHEN** the first debris laser is queued
- **THEN** the screen dims around the scrap counter, it blinks for 3 seconds and the scrap dialogue is shown

#### Scenario: Full queue without scan starts the Submit cue
- **WHEN** the queue reaches N actions and the scan was not queued in this round
- **THEN** the screen dims around the Submit button, it blinks for 3 seconds and the submit dialogue is shown, after which it is enabled for a click

#### Scenario: Cue input is ignored
- **WHEN** a cue is blinking or its dialogue is shown and the player clicks a tile, HUD control or key
- **THEN** nothing changes until the cue finishes

### Requirement: Tutorial cue dialogue texts
The explanation lines SHALL be: the queue bar `AS A SPACE-SHIP COMMANDER YOU HAVE TO PLAN YOUR MOVES AHEAD` and `ONCE READY YOUR SHIP WILL EXECUTE THE PLAN STEP BY STEP`; the O2 bar `OXYGEN IS A RARE RESOURCE, NEVER RUN OUT OF IT`; the fuel bar `FUEL IS NECESSARY TO NOT GET STRANDED IN SPACE`; the scrap counter `SCRAP IS SPENT AT THE STATION ON FUEL AND UPGRADES`; the Submit button `COMMANDER YOU ARE READY TO SUBMIT YOUR ORDERS`.

#### Scenario: Oxygen cue text
- **WHEN** the O2 cue dialogue is shown
- **THEN** its line is `OXYGEN IS A RARE RESOURCE, NEVER RUN OUT OF IT`

#### Scenario: Fuel cue text
- **WHEN** the fuel cue dialogue is shown
- **THEN** its line is `FUEL IS NECESSARY TO NOT GET STRANDED IN SPACE`

#### Scenario: Scrap cue text
- **WHEN** the scrap cue dialogue is shown
- **THEN** its line is `SCRAP IS SPENT AT THE STATION ON FUEL AND UPGRADES`

#### Scenario: Submit cue text
- **WHEN** the Submit cue dialogue is shown
- **THEN** its line is `COMMANDER YOU ARE READY TO SUBMIT YOUR ORDERS`

### Requirement: Ability dialogues open on arming
Arming the laser for the first time SHALL open the mining dialogue (`MINING WITH THE LASER YIELDS FUEL, OXYGEN AND SCRAP`) in the dialogue box at once, with no 3-second blink. Arming Scan SHALL open the scan dialogue (`SCANNING REVEALS NEARBY OBSTACLES AND RESOURCES`) in the dialogue box at once.

#### Scenario: Arming the laser starts the mining dialogue
- **WHEN** the player arms the laser on the laser slot step
- **THEN** the mining dialogue is shown in the dialogue box at once

#### Scenario: Arming Scan starts the scan dialogue
- **WHEN** the player arms Scan on the Scan slot step
- **THEN** the scan dialogue is shown in the dialogue box at once

## REMOVED Requirements

### Requirement: Cockpit is revealed step by step
**Reason**: The tutorial now reveals the cockpit in the scripted order (ability slots at the laser slot step, O2/fuel bars after the first ice hit, stats at the first debris hit).
**Migration**: Use `Cockpit is revealed step by step with mining` in this delta.

### Requirement: Path step highlights the next guided tile
**Reason**: The starting block is static, so the route is a fixed script rather than a ranked walkable route through ring pickups.
**Migration**: Use `Path step highlights the next scripted tile` in this delta.

### Requirement: Tutorial cues blink and explain in the dialogue box
**Reason**: The O2, fuel and scrap cues and the immediate mining/scan dialogues replace the pickup-triggered cues.
**Migration**: Use `Tutorial cues blink and explain in the dialogue box with mining` in this delta.
