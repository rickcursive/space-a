# tutorial Specification

## Purpose

Defines the guided tutorial that plays at the start of every new run after the starting dialogue: the cockpit starts empty, reveals its parts one at a time as the player advances (queue bar, O2 bar, fuel bar, Scan slot, full cockpit), pauses with a dimmed screen and blinking control for 3 seconds before showing each explanation line in the dialogue box, walks the player tile by tile along the guided route (preferring the ring pickups and ending closest to the station), fills every action slot of the turn, uses Scan when it fits in the same round or the next one, accepts only the next tutorial action at each step, and ends once the player submits the turn with the scan queued.

## Requirements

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

### Requirement: Escape menu during the tutorial
During tutorial steps, the escape menu SHALL be available as on any other playing-screen moment: pressing `Escape` with no map, dialogue, cue blink or execution active SHALL open the escape menu without changing the tutorial step, revealed cockpit controls, queue or cue, and `RESUME` SHALL return to the same tutorial view. While a tutorial cue dialogue is showing, `Escape` SHALL dismiss the dialogue box completely in the same way as dismissing its last line; while a tutorial cue is blinking with no dialogue box, `Escape` SHALL be ignored. Return to the title from the escape menu SHALL end the tutorial.

#### Scenario: Escape opens the menu during a tutorial step
- **WHEN** a tutorial step is active and the player presses `Escape`
- **THEN** the escape menu opens and the tutorial step, queue, cue and shown cockpit controls are unchanged

#### Scenario: Resume returns to the tutorial
- **WHEN** the escape menu is open during a tutorial step and the player activates `RESUME`
- **THEN** the menu closes and the same tutorial step is shown with the same highlight

#### Scenario: Escape dismisses a tutorial cue dialogue
- **WHEN** a tutorial cue dialogue box is showing and the player presses `Escape`
- **THEN** the dialogue box closes completely and the tutorial continues as after its last line is dismissed

#### Scenario: Escape is ignored during a cue blink
- **WHEN** a tutorial cue is blinking with no dialogue box yet and the player presses `Escape`
- **THEN** the cue keeps blinking and no escape menu opens

### Requirement: Tutorial allows only the next action
While a tutorial step is active on the playing screen, only the input that performs the step's next action SHALL be accepted; any other game input (taps on other tiles, other HUD controls, ability keys, submit, undo) SHALL be ignored without changing the game state. On a tile-targeting tutorial step (path, laser slot, laser target, scan target and their salvage steps) a tap on the accepted tile SHALL perform the step's action on that tap, on any device and without any prior hover. On the laser slot and laser target steps the accepted tile is the phase's resource tile and the tap SHALL be accepted whether or not the laser is armed. A tap on any other tile during those steps SHALL NOT set or move the hovered target, SHALL NOT show a path preview or target marker, and SHALL NOT change the queue. Mouse hover previews as usual. Window resize and frame ticks SHALL continue to work. While a tutorial cue (blink phase or dialogue) is active, game input SHALL be ignored, except that `Escape` dismisses the cue dialogue box and `Space` advances it as before.

#### Scenario: Touch tap commits the guided tile on the first tap
- **WHEN** a path, laser slot, laser target or scan target step is active and the player taps the highlighted tile, on a touch device or with a mouse and with no prior hover
- **THEN** the step's action is performed (the move, laser or scan is queued) and the tutorial advances or opens its dialogue as on a mouse click

#### Scenario: Wrong actions are ignored
- **WHEN** a tutorial step is active and the player taps a tile, HUD control or key that is not the step's next action
- **THEN** the queue, armed ability, ship, resources, turn and tutorial step are unchanged

#### Scenario: Off-target taps leave no preview
- **WHEN** a tile-targeting tutorial step is active and the player taps a tile other than the accepted one
- **THEN** the hovered target, path preview, target marker and queue are unchanged

#### Scenario: Hover still works
- **WHEN** a tutorial step is active and the pointer moves over the world
- **THEN** the hovered tile updates as usual

#### Scenario: Frame ticks still advance the tutorial
- **WHEN** a tutorial step is active and frames arrive
- **THEN** the tutorial clock and blink still advance

### Requirement: Tutorial fills the whole turn before submitting
During the tutorial the Submit button SHALL be hidden until the Submit cue or the Submit step (when the queue holds all N actions), then drawn disabled/refused until the Submit cue has finished. Submit or `Space` SHALL be ignored until the tutorial is on its Submit step with the queue holding all N actions. The Undo button SHALL be drawn disabled and Undo SHALL be ignored while the tutorial is active.

#### Scenario: Submit is refused before the queue is full
- **WHEN** the tutorial is active with fewer than N queued actions and the player activates Submit or presses `Space`
- **THEN** the turn does not start and the queue and tutorial step are unchanged

#### Scenario: Submit is enabled on a full queue
- **WHEN** the tutorial reaches its Submit step with the queue holding N actions
- **THEN** the Submit button is drawn enabled and submitting starts the turn

#### Scenario: Undo is disabled during the tutorial
- **WHEN** the tutorial is active and the player activates Undo
- **THEN** the queue is unchanged and the Undo button is drawn disabled

### Requirement: Scan is offered in the same round when it fits
When the ring mineable tiles are queued and some unseen tile's path plus Scan fills the queue to all N actions (using the armed Scan's reduced move budget), the tutorial SHALL move to the Scan slot step in the same round. Otherwise the tutorial SHALL keep filling the queue with moves towards unseen tiles and submit the turn, offering the Scan slot step in the next round.

#### Scenario: Scan fits in the same round
- **WHEN** the ring mineable tiles are queued and at least one unseen tile is reachable whose path plus Scan fills the queue to N actions
- **THEN** the tutorial moves to the Scan slot step before the turn is submitted

#### Scenario: Scan waits for the next round
- **WHEN** the ring mineable tiles are queued and no unseen tile's path plus Scan fills the queue to N actions
- **THEN** the tutorial fills the remaining actions with guided moves (inside the known cluster before the first Scan) and submits; after the turn it moves to the Scan slot step

### Requirement: Scan step highlights the Scan slot
On the Scan slot step the tutorial SHALL highlight ability slot `1` (the Scan slot) with a blinking border. Only clicking or tapping the slot or pressing `1` SHALL be accepted, and the step SHALL advance when the Scan ability becomes armed.

#### Scenario: Scan slot blinks
- **WHEN** the tutorial reaches the Scan slot step
- **THEN** the Scan slot is outlined and its border blinks over time

#### Scenario: Arming Scan advances the step
- **WHEN** the Scan slot step is shown and the player clicks the Scan slot or presses `1`
- **THEN** Scan is armed and the tutorial moves to the scan target step

#### Scenario: Other actions are ignored on the Scan step
- **WHEN** the Scan slot step is shown and the player taps a tile or submits
- **THEN** nothing changes and the tutorial stays on the Scan step

### Requirement: Scan target step highlights eligible unseen tiles
While the scan target step is shown and Scan is armed, the tutorial SHALL highlight every eligible tile: an unseen tile reachable with the armed Scan's reduced move budget whose path plus `Scan` fills the queue to all N actions (no shorter scan positions are eligible, so the queue is never left short). Only clicking a highlighted eligible tile SHALL be accepted; it SHALL queue the path and `Scan`, show the scan dialogue, and move to the Submit step or the next path step.

#### Scenario: Eligible unseen tiles are highlighted
- **WHEN** the scan target step is shown and Scan is armed
- **THEN** each unseen tile reachable within the reduced budget whose path plus Scan fills the queue to N actions is highlighted

#### Scenario: Committing Scan on an eligible tile advances
- **WHEN** the player clicks a highlighted eligible tile while Scan is armed
- **THEN** the path and `Scan` are queued, the scan dialogue is shown, and the tutorial moves to the Submit step when the queue is full or back to the path step otherwise

#### Scenario: Other clicks and disarming are ignored
- **WHEN** the player clicks a known tile, the ship tile, a tile whose scan would leave the queue short or a tile beyond the reachable budget, or activates the Scan slot again, during the scan target step
- **THEN** nothing changes and the tutorial stays on the scan target step with the highlight intact

### Requirement: Submit step highlights the Submit button
On the Submit step with the queue holding all N actions, the tutorial SHALL highlight the Submit button (blinking), and submit SHALL only be accepted once any Submit cue has finished. Once the player submits, the turn executes, the tutorial ends and the full cockpit is shown.

#### Scenario: Submit button is highlighted and enabled
- **WHEN** the tutorial reaches the Submit step with a full queue after its Submit cue
- **THEN** the Submit button is highlighted, drawn enabled and submitting starts the turn

#### Scenario: Submitting runs the turn and continues the tutorial
- **WHEN** the Submit step is shown with the scan queued and the player submits the turn
- **THEN** the turn executes and the tutorial ends with the full cockpit shown

### Requirement: Tutorial overlay presentation
The tutorial SHALL draw its highlight on the canvas in the pixel-art style: a highlight outline around the highlighted HUD control or world tile, with a blinking border on the Scan slot, the guided path tile and cockpit cues, and the cue dialogue in the existing dialogue box. The blink SHALL be driven by the frame clock, and the game SHALL be considered animating while a tutorial step is shown so frames keep arriving.

#### Scenario: Highlight is drawn
- **WHEN** a tutorial step is active
- **THEN** the highlighted control or tile is outlined on the canvas

#### Scenario: Scan slot border blinks over time
- **WHEN** the Scan slot step is shown and frames advance
- **THEN** the Scan slot's blinking border alternates between shown and hidden states over time

#### Scenario: Guided tile border blinks
- **WHEN** the path step is shown and frames advance
- **THEN** the highlighted tile's border alternates between shown and hidden

#### Scenario: Frames keep running during the tutorial
- **WHEN** a tutorial step is active
- **THEN** the game reports itself as animating so the browser keeps delivering frames

### Requirement: Tutorial ends when the run ends
If the run ends (lost) while the tutorial is still active, the tutorial SHALL end and the result screen SHALL be shown without any tutorial highlight.

#### Scenario: Run loss during the tutorial
- **WHEN** a turn resolves with fuel or oxygen at zero away from the station while a tutorial step is active
- **THEN** the result screen is shown and no tutorial overlay is drawn

### Requirement: Scripted tutorial turn 1 (mine scrap debris)
The tutorial SHALL follow a fixed script on the static starting block. Turn 1: the path step highlights `(0,-1)`; after the click the laser slot step blinks ability slot `3`; arming the laser opens the mining dialogue once, then the laser target step highlights the mineable debris at `(-1,-1)`; each click of the debris, whether the laser was armed first or clicked directly, queues one `Laser` on it (three hits total). After the first hit the scrap cue and scrap counter highlight play; after the third hit the Submit step opens.

#### Scenario: Turn 1 path highlights (0,-1)
- **WHEN** the tutorial opens after the starting dialogue
- **THEN** the highlighted tile is `(0,-1)` and clicking it queues one North and advances to the laser slot step

#### Scenario: Arming the laser opens the mining dialogue
- **WHEN** the player activates slot `3` at the laser slot step
- **THEN** the laser is armed, the mining dialogue opens in the dialogue box and the step moves to the laser target step

#### Scenario: Each debris click queues one laser hit
- **WHEN** the player clicks the mineable debris at `(-1,-1)` on the laser slot or laser target step, with the laser armed or with no ability armed
- **THEN** one `Laser` on `(-1,-1)` is appended to the queue and the laser is disarmed

#### Scenario: The first debris hit starts the scrap cue
- **WHEN** the first debris laser is queued
- **THEN** the scrap cue starts and the scrap counter is shown

#### Scenario: The third debris hit opens the Submit step
- **WHEN** three debris lasers are queued
- **THEN** the tutorial moves to the Submit step with the queue holding four actions

### Requirement: Scripted tutorial turn 2 (mine fuel ice)
Turn 2 SHALL follow the fixed script: after the first turn is submitted and finishes, the salvage path step highlights `(0,0)` then `(0,1)`; the ice at `(1,1)` is clicked on the salvage slot or target step, armed or directly, to queue each hit; after the first ice hit the O2 cue and O2 bar, then the fuel cue and fuel bar, play; the second hit fills the queue and opens the Submit step.

#### Scenario: Turn 2 guides the fuel ice
- **WHEN** the first turn is submitted and finishes
- **THEN** the salvage path highlights `(0,0)` then `(0,1)`, the ice at `(1,1)` is clicked twice (armed on the salvage target step or directly), the O2 then fuel cues and bars play after the first hit, and the Submit step opens after the second

### Requirement: Laser steps accept a direct click on the resource
During the tutorial's laser slot and laser target steps of a scripted turn, a tap on the highlighted resource tile SHALL be accepted whether or not the laser is armed, queueing one `Laser` on that tile as a direct click does in normal play and advancing the step and cues as the armed click does. On turn 1 the mining dialogue SHALL open once on the first accepted click when it has not been shown yet. The resource tile SHALL be highlighted on both steps.

#### Scenario: Direct click at the laser slot step queues a hit
- **WHEN** the laser slot step is shown (turn 1 debris at `(-1,-1)` or turn 2 ice at `(1,1)`) and the player clicks the highlighted resource tile with no ability armed
- **THEN** one `Laser` on the resource tile is appended to the queue, the laser is not armed, and the step and cues advance as after an armed click

#### Scenario: Direct click on the target step queues a hit
- **WHEN** the laser target step is shown and the player clicks the highlighted resource tile with no ability armed
- **THEN** one `Laser` on the resource tile is appended to the queue and the step and cues advance as after an armed click

#### Scenario: First direct click opens the mining dialogue once
- **WHEN** the player's first debris click in turn 1 is a direct click with no ability armed
- **THEN** the mining dialogue opens once before the scrap cue, and later clicks do not reopen it

#### Scenario: Resource tile is highlighted on both laser steps
- **WHEN** the laser slot or laser target step is shown, armed or not
- **THEN** the phase's resource tile is outlined on the canvas

#### Scenario: Other inputs are ignored on the laser slot step
- **WHEN** a laser slot step is shown and the player taps any tile other than the resource tile, activates another ability slot or submits
- **THEN** nothing changes and the tutorial stays on the step

### Requirement: Scripted tutorial turn 3 (scan and finish)
Turn 3 SHALL follow the fixed script: after the second turn is submitted and finishes, the Scan slot blinks; arming Scan opens the scan dialogue at once and the scan target step highlights eligible unseen tiles; selecting one fills the queue and moves to the Submit step, and submitting ends the tutorial.

#### Scenario: Turn 3 scans and ends the tutorial
- **WHEN** the second turn is submitted and finishes
- **THEN** the Scan slot blinks, arming Scan opens the scan dialogue and the scan target step, selecting a highlighted tile queues the scan and fills the queue, and submitting ends the tutorial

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
