# debug-overlay Specification

## Purpose

Lets a player reveal a hidden on-canvas debug readout of the world seed and the ship's current coordinates by entering a cheat action queue, so a run can be reproduced or diagnosed without cluttering the normal UI.

## Requirements

### Requirement: Cheat code toggles the debug overlay
Submitting a turn whose queue is exactly `N`, `S`, `E`, `W` SHALL toggle the debug overlay on or off. The turn SHALL resolve normally (actions execute, fuel and oxygen tick, turn counter advances) and the overlay toggle SHALL NOT alter game rules. Any other queue SHALL NOT toggle it. The cheat SHALL only apply while a run is playing and not executing a turn.

#### Scenario: N, S, E, W then Submit turns the overlay on
- **WHEN** the player queues `North`, `South`, `East`, `West` and submits the turn
- **THEN** the turn resolves as usual and the debug overlay is shown

#### Scenario: The code toggles the overlay off again
- **WHEN** the debug overlay is on and the player queues `N`, `S`, `E`, `W` and submits again
- **THEN** the turn resolves and the debug overlay is hidden

#### Scenario: Other queues do not toggle the overlay
- **WHEN** the player submits a turn whose queue is not exactly `N`, `S`, `E`, `W`
- **THEN** the debug overlay state is unchanged

#### Scenario: The cheat turn is a normal turn
- **WHEN** the cheat turn resolves from the start tile
- **THEN** the ship returns to the start tile, fuel and oxygen each drop by one, and the turn counter increases by one

#### Scenario: The cheat is ignored outside a playing turn
- **WHEN** the game is on the title, help or result screen, or a submitted turn is still executing
- **THEN** submitting does not change the debug overlay state

### Requirement: Debug state persists across runs
Once toggled on, the debug overlay SHALL remain enabled when a new run starts (`Start` or `Play again`), until toggled off by the cheat code again. A fresh page load SHALL start with the overlay disabled.

#### Scenario: Play again keeps the overlay on
- **WHEN** the debug overlay is on and the player starts a new run from the title or result screen
- **THEN** the new run shows the debug overlay

#### Scenario: Fresh load starts with the overlay hidden
- **WHEN** the page loads and a run is started without entering the cheat code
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
The debug panel SHALL NOT capture or alter pointer input: clicks and pointer movement over it SHALL behave as world input, and it SHALL NOT change HUD, tile menu or screen hit-testing.

#### Scenario: Pointer over the panel acts on the world
- **WHEN** the overlay is enabled and the player clicks or moves the pointer over the panel area
- **THEN** the event is handled as tile tap or hover for the tile under the pointer
