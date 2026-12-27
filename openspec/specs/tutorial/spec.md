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
While a tutorial step is active on the playing screen, only the input that performs the step's next action SHALL be accepted; any other game input (taps on other tiles, other HUD controls, ability keys, submit, undo) SHALL be ignored without changing the game state. Pointer hover, window resize and frame ticks SHALL continue to work. While a tutorial cue (blink phase or dialogue) is active, game input SHALL be ignored, except that `Escape` dismisses the cue dialogue box and `Space` advances it as before.

#### Scenario: Wrong actions are ignored
- **WHEN** a tutorial step is active and the player taps a tile, HUD control or key that is not the step's next action
- **THEN** the queue, armed ability, ship, resources, turn and tutorial step are unchanged

#### Scenario: Hover still works
- **WHEN** a tutorial step is active and the pointer moves over the world
- **THEN** the hovered tile updates as usual

#### Scenario: Frame ticks still advance the tutorial
- **WHEN** a tutorial step is active and frames arrive
- **THEN** the tutorial clock and blink still advance

### Requirement: Cockpit is revealed step by step
During the tutorial the cockpit SHALL start empty (only the world is drawn). The queue bar (queue slots) SHALL appear after the first valid path tile is clicked; the O2 bar after the O2 tile is clicked; the fuel bar after the fuel tile is clicked; the ability slots only when the Scan slot step starts (same timing as its blinking border), never during the preceding turn execution; the Submit button only when the player has to submit (the Submit cue or the Submit step); and the SAL/TURN stats when the full cockpit is shown after the scan is queued.

#### Scenario: Empty cockpit before the first click
- **WHEN** the tutorial opens after the starting dialogue
- **THEN** the queue, Submit, ability slots, fuel bar, O2 bar and SAL/TURN stats are not drawn

#### Scenario: Queue bar appears on the first tile
- **WHEN** the player clicks the first highlighted tutorial tile
- **THEN** the queue bar (queue slots) is drawn and the Submit button is still hidden

#### Scenario: Resource bars appear on pickup clicks
- **WHEN** the player clicks the highlighted tile holding the O2 cluster or the fuel canister
- **THEN** the matching O2 or fuel bar is drawn alongside the queue bar

#### Scenario: Full cockpit after the scan
- **WHEN** the player queues the Scan action
- **THEN** the full cockpit (all controls and stats) is drawn

#### Scenario: Ability slots appear with the Scan slot blink
- **WHEN** the first turn executes and the tutorial moves to the Scan slot step
- **THEN** the ability slots are not drawn during turn execution and appear together with the blinking border around the Scan slot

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

### Requirement: Path step highlights the next guided tile
The path step SHALL highlight one tile at a time with a blinking border: the first tile of a walkable route from the end of the current queue that fills the remaining action slots, prefers routes that pass the most pending ring pickups (O2 or fuel), and among those ends as close to the station as possible. Before the first Scan is queued, the route SHALL stay inside the known (visible) tiles; after it, unseen tiles are allowed. The route SHALL NOT revisit the ship's tile or an already queued tile. Only clicking the highlighted tile SHALL be accepted, and it SHALL queue one move along that route.

#### Scenario: First tile starts the guided route
- **WHEN** the tutorial begins on a new run
- **THEN** the highlighted tile is the first step of the guided route and clicking it queues one move

#### Scenario: The route ends closest to the station
- **WHEN** two walkable routes of the same length and the same number of pending ring pickups visited exist for the remaining action slots
- **THEN** the route whose end tile is the tile closest to the station is chosen

#### Scenario: The route stays inside the visible cluster before the first scan
- **WHEN** the path step is shown before any Scan has been queued in the tutorial
- **THEN** every tile on the guided route is a known tile

#### Scenario: The route prefers a pending ring pickup
- **WHEN** a walkable route fills the remaining action slots and visits more pending ring pickups than another route that ends closer to the station
- **THEN** the route visiting more pending ring pickups is chosen; among routes visiting the same pickups, the one reaching a pickup earliest is preferred

#### Scenario: The route collects both pickups on the left in one turn
- **WHEN** the ship is at the centre with one pending ring pickup at the top-left and the other at the bottom-left
- **THEN** the first tile goes up, followed by left, down and down, visiting both pickups in one turn

#### Scenario: The route turns towards the nearest pickup
- **WHEN** the ship is at the centre with fuel at the bottom-left and O2 at the top-right
- **THEN** the first tile goes left and the next tile goes down towards the fuel canister

#### Scenario: The route continues tile by tile
- **WHEN** the player clicks the highlighted tiles
- **THEN** each click queues the next step of the guided route until the queue holds N actions

#### Scenario: Only the highlighted tile is accepted
- **WHEN** the path step is shown and the player clicks any other tile, the Scan slot or Submit
- **THEN** nothing changes and the tutorial stays on the path step

#### Scenario: The guided tile border blinks
- **WHEN** the path step is shown and frames advance
- **THEN** the highlighted tile's border alternates between visible and hidden over time

#### Scenario: The queue fills to all N actions
- **WHEN** the player clicks the highlighted tiles until the queue holds N actions
- **THEN** the tutorial moves to the Submit step

### Requirement: Tutorial cues blink and explain in the dialogue box
A tutorial cue SHALL dim the whole screen except the relevant cockpit control, blink that control for 3 seconds, then show its explanation line in the existing dialogue box (dismissed with a click or `Space`), and return to the tutorial view. The cues are: the queue bar (two lines: `AS A SPACE-SHIP COMMANDER YOU HAVE TO PLAN YOUR MOVES AHEAD`, `ONCE READY YOUR SHIP WILL EXECUTE THE PLAN STEP BY STEP`), the O2 bar (`OXYGEN IS A RARE RESOURCE, NEVER RUN OUT OF IT`), the fuel bar (`FUEL IS NECESSARY TO NOT GET STRANDED IN SPACE`) and the Submit button (`COMMANDER YOU ARE READY TO SUBMIT YOUR ORDERS`). Queuing Scan SHALL show the scan dialogue (`SCANNING REVEALS NEARBY OBSTACLES AND RESOURCES`) in the dialogue box at once.

#### Scenario: First tile click starts the queue cue
- **WHEN** the player clicks the first highlighted tile
- **THEN** the screen dims around the queue bar, the queue bar blinks for 3 seconds and the two-line plan dialogue is shown

#### Scenario: O2 pickup click starts the O2 cue
- **WHEN** the player clicks the highlighted O2 cluster tile
- **THEN** the screen dims around the O2 bar, the O2 bar blinks for 3 seconds and the oxygen dialogue is shown

#### Scenario: Fuel pickup click starts the fuel cue
- **WHEN** the player clicks the highlighted fuel canister tile
- **THEN** the screen dims around the fuel bar, the fuel bar blinks for 3 seconds and the fuel dialogue is shown

#### Scenario: Full queue without scan starts the Submit cue
- **WHEN** the queue reaches N actions and the scan was not queued in this round
- **THEN** the screen dims around the Submit button, it blinks for 3 seconds and the submit dialogue is shown, after which it is enabled for a click

#### Scenario: Scan dialogue shows when Scan is queued
- **WHEN** the player queues Scan on an eligible unseen tile
- **THEN** the scan dialogue is shown in the dialogue box

#### Scenario: Cue input is ignored
- **WHEN** a cue is blinking or its dialogue is shown and the player clicks a tile, HUD control or key
- **THEN** nothing changes until the cue finishes

### Requirement: Scan is offered in the same round when it fits
When both pickups are queued and some unseen tile's path plus Scan fills the queue to all N actions (using the armed Scan's reduced move budget), the tutorial SHALL move to the Scan slot step in the same round. Otherwise the tutorial SHALL keep filling the queue with moves towards unseen tiles and submit the turn, offering the Scan slot step in the next round.

#### Scenario: Scan fits in the same round
- **WHEN** the pickups are queued and at least one unseen tile is reachable whose path plus Scan fills the queue to N actions
- **THEN** the tutorial moves to the Scan slot step before the turn is submitted

#### Scenario: Scan waits for the next round
- **WHEN** the pickups are queued and no unseen tile's path plus Scan fills the queue to N actions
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
