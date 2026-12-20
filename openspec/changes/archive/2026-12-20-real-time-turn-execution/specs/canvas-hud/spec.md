# Delta for canvas-hud

## MODIFIED Requirements

### Requirement: World area reserved above the HUD
The world grid SHALL be laid out in the canvas area above the HUD bar; the HUD bar SHALL occupy a fixed logical height at the bottom of the logical buffer (48 logical px, or 88 logical px when the window width is below 720 px). No world tile SHALL be drawn underneath the HUD bar. The world view SHALL be anchored to a camera tile (the tile shown at the centre of the world area) rather than pinned to the ship: the ship SHALL be free to move within a dead-zone margin around the centre and SHALL stay centred only when the camera re-centres.

#### Scenario: Grid fits the world area
- **WHEN** the canvas is laid out at the logical size
- **THEN** the number of visible tile rows is derived from the logical height minus the HUD bar height, and the ship starts centred in the world area

#### Scenario: Resizing re-lays out the grid
- **WHEN** the window is resized
- **THEN** the logical buffer, the world grid and the HUD bar update so the world fills the new world area above the HUD

#### Scenario: HUD does not cover world tiles
- **WHEN** the game is drawn in any state
- **THEN** every visible tile lies fully above the top edge of the HUD bar

#### Scenario: Ship moves within the dead zone without moving the view
- **WHEN** the ship stays within the dead-zone margin around the world-area centre
- **THEN** the camera tile does not change and the world tiles stay put while the ship moves across them

## ADDED Requirements

### Requirement: Camera dead zone and smooth re-centring
The camera SHALL remain fixed while the ship is inside a dead-zone margin of about two tiles (clamped to at most half the visible grid in each axis, so narrow viewports still work). When the ship's tile moves beyond the margin, the camera SHALL smoothly pan so the ship is centred again; the camera SHALL NOT snap and SHALL NOT re-centre on every move.

#### Scenario: Crossing the margin pans the camera
- **WHEN** the ship moves to a tile beyond the dead-zone margin
- **THEN** the camera pans over a short duration until the ship is centred in the world area

#### Scenario: Small moves keep the view still
- **WHEN** the ship moves to a tile still inside the dead-zone margin
- **THEN** the camera does not move

#### Scenario: Re-centring is smooth
- **WHEN** the camera re-centres
- **THEN** the world shifts continuously over several frames rather than jumping in one frame

#### Scenario: Margin fits narrow viewports
- **WHEN** the visible grid is too small to hold the default margin
- **THEN** the margin is clamped to at most half the visible columns or rows so the ship can still be centred

### Requirement: Ship movement animation
During a turn's execution, a move action SHALL animate the ship smoothly from its current tile to the destination tile over a short duration rather than teleporting. The ship SHALL render at a fractional position between the two tiles while the tween runs.

#### Scenario: Move tweens between tiles
- **WHEN** a queued move action executes and the move succeeds
- **THEN** the ship renders at intermediate positions between the origin and destination tiles until the tween completes

#### Scenario: Ship lands on the destination tile
- **WHEN** the move tween completes
- **THEN** the ship is drawn at the destination tile before the next action's phase begins

### Requirement: Execution feedback cues
While a turn executes, the canvas SHALL show a visible cue for each outcome: a blocked move nudges the ship toward the debris and springs it back while the debris tile is revealed and flashes; a scan expands a ring over the eight neighbouring tiles; a salvage pickup shows a floating "+2" and flashes the affected HUD gauge; the world tick flashes both gauges as fuel and oxygen drop. Cues SHALL last for the duration of their phase and SHALL clear when the turn finishes.

#### Scenario: Blocked move shows a bump cue
- **WHEN** a queued move targets a debris tile
- **THEN** the ship nudges toward that tile and returns, and the debris tile is shown revealed with a flash

#### Scenario: Scan shows an expanding ring
- **WHEN** a queued Scan action executes
- **THEN** a ring expands outward over the eight neighbouring tiles

#### Scenario: Salvage shows a pickup cue
- **WHEN** a move enters a salvage tile
- **THEN** a floating "+2" appears at the pickup and the matching HUD gauge flashes

#### Scenario: Tick flashes the gauges
- **WHEN** the world tick phase runs
- **THEN** both fuel and oxygen gauges flash as their values drop

#### Scenario: Cues clear after the turn
- **WHEN** the turn's execution finishes
- **THEN** no execution cue remains on screen

### Requirement: HUD queue progress during execution
While a turn executes, the HUD queue SHALL show the remaining actions draining slot by slot as each action completes, with the currently executing action highlighted. Completed actions SHALL disappear from the queue display as they finish.

#### Scenario: Queue drains as actions execute
- **WHEN** a turn with several queued actions executes
- **THEN** each completed action leaves the HUD queue display before the next action starts

#### Scenario: Current action is highlighted
- **WHEN** an action's phase is running
- **THEN** that action's slot is highlighted in the HUD queue display

### Requirement: Frame clock for real-time execution
The game SHALL receive a frame clock from the browser (animation frames) that advances turn execution, ship tweens, feedback cues and camera pans. Game rules SHALL remain independent of the clock and SHALL be testable without it.

#### Scenario: Frames advance the execution
- **WHEN** the browser delivers animation frames during a turn
- **THEN** the executor advances phases and animations according to elapsed time

#### Scenario: Rules do not depend on the clock
- **WHEN** the rule logic resolves a queue without a clock
- **THEN** it produces the same final state as the timed execution
