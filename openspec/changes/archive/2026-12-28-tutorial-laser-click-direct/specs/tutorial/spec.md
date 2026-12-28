# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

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
