# Delta for canvas-hud

## MODIFIED Requirements

### Requirement: Camera dead zone and smooth re-centring
The camera SHALL remain fixed while the ship is inside a dead-zone margin of four tiles (clamped to at most half the visible grid in each axis, so narrow viewports still work). The dead zone SHALL be checked every frame against the ship's animated position. When the ship crosses the margin, the camera SHALL follow to the new centre with a continuous motion that starts from rest and settles softly; it SHALL NOT snap or re-centre on every move.

#### Scenario: Crossing the margin pans the camera
- **WHEN** the ship moves beyond the four-tile dead-zone margin
- **THEN** the camera follows smoothly to the ship's tile as the new centre

#### Scenario: Crossing mid-tween starts the follow before the move lands
- **WHEN** the ship's animated position passes beyond the margin during a move tween
- **THEN** the camera starts following without waiting for the move to land

#### Scenario: Small moves keep the view still
- **WHEN** the ship stays within the four-tile dead-zone margin
- **THEN** the camera does not move

#### Scenario: Re-centring is smooth
- **WHEN** the camera re-centres
- **THEN** the world shifts continuously over several frames, starting from rest and easing to a stop at the centred position rather than jumping in one frame or halting abruptly

#### Scenario: Margin fits narrow viewports
- **WHEN** the visible grid is too small to hold the default margin
- **THEN** the margin is clamped to at most half the visible columns or rows so the ship can still be centred

### Requirement: Frame clock for real-time execution
The game SHALL receive a frame clock from the browser (animation frames) that advances turn execution, ship tweens, feedback cues and the camera follow. Game rules SHALL remain independent of the clock and SHALL be testable without it.

#### Scenario: Frames advance the execution
- **WHEN** the browser delivers animation frames during a turn
- **THEN** the executor advances phases and animations according to elapsed time

#### Scenario: Rules do not depend on the clock
- **WHEN** the rule logic resolves a queue without a clock
- **THEN** it produces the same final state as the timed execution
