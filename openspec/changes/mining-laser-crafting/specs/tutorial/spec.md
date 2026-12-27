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

### Requirement: Cockpit is revealed step by step with mining
During the tutorial the cockpit SHALL start empty (only the world is drawn). The queue bar (queue slots) SHALL appear after the first valid path tile is clicked; the O2 bar after the ring ice tile is mined and oxygen is gained; the fuel bar after a fuel gain; the ability slots only when the Scan slot step starts (same timing as its blinking border), never during the preceding turn execution; the Submit button only when the player has to submit (the Submit cue or the Submit step); and the SAL/TURN stats when the full cockpit is shown after the scan is queued.

#### Scenario: Empty cockpit before the first click
- **WHEN** the tutorial opens after the starting dialogue
- **THEN** the queue, Submit, ability slots, fuel bar, O2 bar and SAL/TURN stats are not drawn

#### Scenario: Queue bar appears on the first tile
- **WHEN** the player clicks the first highlighted tutorial tile
- **THEN** the queue bar (queue slots) is drawn and the Submit button is still hidden

#### Scenario: Resource bars appear on mining gains
- **WHEN** the tutorial mines the ring ice tile and gains oxygen or fuel
- **THEN** the matching O2 or fuel bar is drawn alongside the queue bar

#### Scenario: Full cockpit after the scan
- **WHEN** the player queues the Scan action
- **THEN** the full cockpit (all controls and stats) is drawn

#### Scenario: Ability slots appear with the Scan slot blink
- **WHEN** the first turn executes and the tutorial moves to the Scan slot step
- **THEN** the ability slots are not drawn during turn execution and appear together with the blinking border around the Scan slot

### Requirement: Path step highlights the next guided tile with mining
The path step SHALL highlight one tile at a time with a blinking border: the first tile of a walkable route from the end of the current queue that fills the remaining action slots, prefers routes that pass the most pending ring mineable tiles (the ring mineable debris and ring ice), and among those ends as close to the station as possible. Before the first Scan is queued, the route SHALL stay inside the known (visible) tiles; after it, unseen tiles are allowed. The route SHALL NOT revisit the ship's tile or an already queued tile. Only clicking the highlighted tile SHALL be accepted, and it SHALL queue one move along that route.

#### Scenario: First tile starts the guided route
- **WHEN** the tutorial begins on a new run
- **THEN** the highlighted tile is the first step of the guided route and clicking it queues one move

#### Scenario: The route ends closest to the station
- **WHEN** two walkable routes of the same length and the same number of pending ring mineable tiles visited exist for the remaining action slots
- **THEN** the route whose end tile is the tile closest to the station is chosen

#### Scenario: The route stays inside the visible cluster before the first scan
- **WHEN** the path step is shown before any Scan has been queued in the tutorial
- **THEN** every tile on the guided route is a known tile

#### Scenario: The route prefers a pending ring mineable tile
- **WHEN** a walkable route fills the remaining action slots and visits more pending ring mineable tiles than another route that ends closer to the station
- **THEN** the route visiting more pending ring mineable tiles is chosen; among routes visiting the same tiles, the one reaching one earliest is preferred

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

### Requirement: Tutorial cues blink and explain in the dialogue box with mining
A tutorial cue SHALL dim the whole screen except the relevant cockpit control, blink that control for 3 seconds, then show its explanation line in the existing dialogue box (dismissed with a click or `Space`), and return to the tutorial view. The cues are: the queue bar (two lines: `AS A SPACE-SHIP COMMANDER YOU HAVE TO PLAN YOUR MOVES AHEAD`, `ONCE READY YOUR SHIP WILL EXECUTE THE PLAN STEP BY STEP`), the O2 bar (`OXYGEN IS A RARE RESOURCE, NEVER RUN OUT OF IT`), the fuel bar (`FUEL IS NECESSARY TO NOT GET STRANDED IN SPACE`) and the Submit button (`COMMANDER YOU ARE READY TO SUBMIT YOUR ORDERS`). Queuing Scan SHALL show the scan dialogue (`SCANNING REVEALS NEARBY OBSTACLES AND RESOURCES`) in the dialogue box at once.

#### Scenario: First tile click starts the queue cue
- **WHEN** the player clicks the first highlighted tile
- **THEN** the screen dims around the queue bar, the queue bar blinks for 3 seconds and the two-line plan dialogue is shown

#### Scenario: Mining the ring ice starts the matching resource cue
- **WHEN** the ring ice tile is mined and the gain is oxygen or fuel
- **THEN** the screen dims around that resource bar, it blinks for 3 seconds and the matching oxygen or fuel dialogue is shown

#### Scenario: Full queue without scan starts the Submit cue
- **WHEN** the queue reaches N actions and the scan was not queued in this round
- **THEN** the screen dims around the Submit button, it blinks for 3 seconds and the submit dialogue is shown, after which it is enabled for a click

#### Scenario: Scan dialogue shows when Scan is queued
- **WHEN** the player queues Scan on an eligible unseen tile
- **THEN** the scan dialogue is shown in the dialogue box

#### Scenario: Cue input is ignored
- **WHEN** a cue is blinking or its dialogue is shown and the player clicks a tile, HUD control or key
- **THEN** nothing changes until the cue finishes

## REMOVED Requirements

### Requirement: Cockpit is revealed step by step
**Reason**: The O2 and fuel bars are revealed by mining the ring mineable tiles instead of clicking fuel and oxygen pickups, which no longer exist.
**Migration**: Use `Cockpit is revealed step by step with mining` in this delta.

### Requirement: Path step highlights the next guided tile
**Reason**: Ring pickups are replaced by ring mineable tiles.
**Migration**: Use `Path step highlights the next guided tile with mining` in this delta.

### Requirement: Tutorial cues blink and explain in the dialogue box
**Reason**: The O2 and fuel cues are triggered by mining the ring ice instead of clicking pickups.
**Migration**: Use `Tutorial cues blink and explain in the dialogue box with mining` in this delta.
