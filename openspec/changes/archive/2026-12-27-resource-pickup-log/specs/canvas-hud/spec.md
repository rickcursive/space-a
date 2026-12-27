# Spec Delta

## ADDED Requirements

### Requirement: Pickup log overlay on the left of the world
While the world is drawn, the canvas SHALL draw a pickup log panel in the bottom-left corner of the world area, sitting just above the HUD bar, in the same pixel-art panel style and bitmap font as the minimap, listing recent salvage pickups newest first, each as a gain and resource: `+8 FUEL` in the fuel colour or `+2 O2` in the oxygen colour. The panel SHALL be display only, with no pointer hit area, and SHALL NOT change the HUD bar layout.

#### Scenario: Fuel pickup appears in the log
- **WHEN** a fuel salvage tile is picked up and the world is drawn
- **THEN** the log panel in the bottom-left corner of the world area, just above the HUD bar, shows a `+8 FUEL` entry in the fuel colour

#### Scenario: Oxygen pickup appears in the log
- **WHEN** an oxygen salvage tile is picked up and the world is drawn
- **THEN** the log panel shows a `+2 O2` entry in the oxygen colour

#### Scenario: Newest pickup is shown first
- **WHEN** a fuel pickup is followed by an oxygen pickup
- **THEN** the oxygen entry is drawn above the fuel entry in the log panel

#### Scenario: Log does not block world input
- **WHEN** the player clicks a world tile under the log panel area
- **THEN** the tile is handled as a normal tile tap and no log control responds

#### Scenario: HUD bar is unchanged by the log
- **WHEN** the pickup log is drawn with one or more entries
- **THEN** the HUD bar keeps its normal height and controls and the log stays inside the world area above the HUD bar

#### Scenario: Log adapts to the narrow layout
- **WHEN** the window width is below 720 px and the world is drawn
- **THEN** the log is still drawn inside the world area above the HUD bar without covering the minimap or the HUD controls

### Requirement: Collected pickup flies into the log
When a salvage pickup resolves, its resource sprite SHALL fly from the picked tile along a fast curved path to the log panel border over 0.3 seconds (300 ms), fading out at the end; the pickup's entry SHALL then appear in the log and the flying sprite SHALL disappear. A pickup SHALL NOT be listed in the log while it is still flying.

#### Scenario: Pickup flies from its tile to the log
- **WHEN** a salvage pickup resolves and less than 300 ms of frame time has passed since the pickup
- **THEN** the pickup's resource sprite is drawn along a path from the picked tile toward the log panel border and the log panel does not yet list that pickup

#### Scenario: Entry appears in the log when the flight lands
- **WHEN** 300 ms of frame time have passed since the pickup resolved
- **THEN** the flying sprite is gone and the pickup's entry appears in the log panel

#### Scenario: Flight leads the turn's next action
- **WHEN** a queued turn picks up two salvage tiles in sequence
- **THEN** each pickup flies from its own tile as it resolves, and each is added to the log when its own flight lands

### Requirement: Pickup log entries persist briefly and fade out
Each pickup log entry SHALL stay fully visible for 4 seconds once it appears in the log (after its 0.3 second flight), fading from full to transparent over the last second, then removed — so a pickup remains on screen about 4.3 seconds from resolution. The log SHALL hold at most the 5 most recent entries and SHALL be driven by the frame clock, keeping frames requested while any entry is flying or visible.

#### Scenario: Entry stays visible after the turn finishes
- **WHEN** a salvage pickup resolves and the turn execution ends
- **THEN** the pickup's log entry is still shown for the remaining part of its 4 second lifetime

#### Scenario: Entry fades before it disappears
- **WHEN** a pickup log entry is in the last second of its lifetime
- **THEN** it is drawn with reduced opacity that falls to transparent as the lifetime ends, and it is removed once the lifetime has elapsed

#### Scenario: Several pickups in one turn all appear
- **WHEN** a queued turn picks up fuel and then oxygen
- **THEN** both entries are shown, newest first, until each entry's own lifetime elapses

#### Scenario: Log keeps only the most recent entries
- **WHEN** more than 5 salvage pickups resolve within the log lifetime
- **THEN** only the 5 most recent entries are shown and the oldest is dropped

#### Scenario: Frames continue while the log is visible
- **WHEN** the turn execution has ended and a log entry is still fading
- **THEN** the game keeps requesting animation frames and is not treated as idle until the entry disappears

### Requirement: Pickup log is transient
The pickup log SHALL be ephemeral: it SHALL NOT be stored in the saved run or restored from a save, and starting a new run SHALL clear all entries. Pickups resolved without the frame clock SHALL still be logged, with entries ageing only as frames advance.

#### Scenario: New run starts with an empty log
- **WHEN** the player starts a new run or plays again after a run with logged pickups
- **THEN** the pickup log has no entries

#### Scenario: Saved run has no log state
- **WHEN** a run with visible log entries is saved and restored
- **THEN** the saved data contains no log entries and the restored run's log is empty

#### Scenario: Log entries age only with frames
- **WHEN** pickups resolve without any animation frames being delivered
- **THEN** their entries remain in the log unchanged until frames advance
