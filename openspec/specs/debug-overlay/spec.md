# debug-overlay Specification

## Purpose

Lets a player reveal a hidden on-canvas debug readout of the world seed and the ship's current coordinates by tapping the ship's tile five times in a row, so a run can be reproduced or diagnosed at any point during a run, including the starting dialogue and tutorial, without cluttering the normal UI.

## Requirements

### Requirement: Five consecutive ship taps toggle the debug overlay
Five consecutive taps on the ship's tile SHALL toggle the debug overlay on or off. Any other click SHALL reset the consecutive tap count to zero, as SHALL starting a new run. The gesture SHALL NOT alter game state other than the overlay flag, and normal click behaviour for the same clicks SHALL still apply.

#### Scenario: Five ship taps turn the overlay on
- **WHEN** the player taps the ship's tile five times in a row on a fresh run
- **THEN** the debug overlay is shown and the run state is otherwise unchanged

#### Scenario: Five more ship taps turn the overlay off
- **WHEN** the debug overlay is on and the player taps the ship's tile five times in a row
- **THEN** the debug overlay is hidden

#### Scenario: Four ship taps are not enough
- **WHEN** the player taps the ship's tile four times in a row
- **THEN** the debug overlay state is unchanged

#### Scenario: A click elsewhere resets the count
- **WHEN** the player taps the ship's tile four times, clicks anywhere that is not the ship's tile (another tile, a HUD button or a dialogue tap), then taps the ship's tile once
- **THEN** the debug overlay state is unchanged

#### Scenario: A new run resets the tap count
- **WHEN** the player taps the ship's tile four times in a run and then starts a new run and taps it once
- **THEN** the debug overlay state is unchanged

### Requirement: Tap gesture works across playing input states
The five-tap gesture SHALL count on the playing screen while the starting dialogue is active, during any tutorial step or cue, while a submitted turn is executing, and during normal play. It SHALL be ignored on the title, how-to-play, station and result screens.

#### Scenario: The gesture works during the starting dialogue
- **WHEN** the starting dialogue is active and the player taps the ship's tile five times in a row
- **THEN** the debug overlay is shown and the taps still advance the dialogue as canvas taps normally do

#### Scenario: The gesture works during the tutorial
- **WHEN** any tutorial step or tutorial cue is active and the player taps the ship's tile five times in a row
- **THEN** the debug overlay is shown and the tutorial step, queue and cockpit reveal are unchanged

#### Scenario: The gesture works during turn execution
- **WHEN** a submitted turn is executing and the player taps the ship's tile five times in a row
- **THEN** the debug overlay is shown and the executing turn is unchanged

#### Scenario: The gesture is ignored outside the playing screen
- **WHEN** the title, how-to-play, station or result screen is shown and the player clicks the ship's tile position five times
- **THEN** the debug overlay state is unchanged

### Requirement: Debug state persists across runs
Once toggled on, the debug overlay SHALL remain enabled when a new run starts (`Start` or `Play again`), until toggled off by the gesture again. A fresh page load SHALL start with the overlay disabled.

#### Scenario: Play again keeps the overlay on
- **WHEN** the debug overlay is on and the player starts a new run from the title or result screen
- **THEN** the new run shows the debug overlay

#### Scenario: Fresh load starts with the overlay hidden
- **WHEN** the page loads and a run is started without tapping the ship five times
- **THEN** the debug overlay is not shown

### Requirement: Debug overlay shows the seed and ship coordinates
While the overlay is enabled and a run exists, the canvas SHALL draw a debug panel showing the world seed and the ship's current tile coordinates (`X` and `Y`), using the existing pixel bitmap font and panel style. The values SHALL reflect the current run's seed and the ship's position as the run progresses. The panel SHALL NOT be drawn on the title or how-to-play screens.

#### Scenario: Overlay shows the seed and coordinates
- **WHEN** the overlay is enabled during a run
- **THEN** the panel displays the run's seed and the ship's current `X` and `Y` coordinates

#### Scenario: Coordinates update as the ship moves
- **WHEN** the ship moves to a new tile during a run with the overlay enabled
- **THEN** the panel shows the ship's new coordinates

#### Scenario: New run shows the new seed
- **WHEN** a new run starts with the overlay enabled
- **THEN** the panel shows the new run's seed and the starting coordinates

#### Scenario: No panel on title or help screens
- **WHEN** the title or how-to-play screen is shown
- **THEN** no debug panel is drawn

### Requirement: Debug overlay is non-interactive
The debug panel SHALL NOT capture or alter pointer input: clicks and pointer movement over it SHALL behave as world input, and it SHALL NOT change HUD or screen hit-testing.

#### Scenario: Pointer over the panel acts on the world
- **WHEN** the overlay is enabled and the player clicks or moves the pointer over the panel area
- **THEN** the event is handled as tile tap or hover for the tile under the pointer
