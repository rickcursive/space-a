# Spec Delta

## MODIFIED Requirements

### Requirement: Pickup log overlay on the left of the world
While the world is drawn, the canvas SHALL draw a pickup log panel in the bottom-left corner of the world area, sitting just above the HUD bar, in the same pixel-art panel style and bitmap font as the minimap, listing recent mining yields newest first, each as a gain and resource: `+<amount> FUEL` in the fuel colour, `+<amount> O2` in the oxygen colour or `+<amount> SCR` in the scrap colour, where the amount is the scrap, fuel or oxygen the hit granted (a debris hit can grant 2 scrap). A hit that yields both fuel and oxygen SHALL log both entries. The panel SHALL be display only, with no pointer hit area, and SHALL NOT change the HUD bar layout.

#### Scenario: Fuel yield appears in the log
- **WHEN** a laser hit on ice yields fuel and the world is drawn
- **THEN** the log panel in the bottom-left corner of the world area, just above the HUD bar, shows a `+<amount> FUEL` entry in the fuel colour

#### Scenario: Oxygen yield appears in the log
- **WHEN** a laser hit on ice yields at least 1 oxygen and the world is drawn
- **THEN** the log panel shows a `+<amount> O2` entry in the oxygen colour

#### Scenario: An ice hit yielding both logs two entries
- **WHEN** a laser hit on ice yields both fuel and oxygen and the world is drawn
- **THEN** the log panel shows a fuel entry and an oxygen entry for that hit, both with their own amounts, and an exhausting ice hit also logs a `+1 SCR` entry

#### Scenario: A zero oxygen roll is not logged
- **WHEN** a laser hit on ice rolls 0 oxygen
- **THEN** only the fuel entry is added for that hit and no oxygen entry appears

#### Scenario: Scrap yield appears in the log
- **WHEN** a laser hit on mineable debris yields scrap, or a laser hit exhausts an ice tile, and the world is drawn
- **THEN** the log panel shows a `+<amount> SCR` entry in the scrap colour, with the amount the hit granted

#### Scenario: Exhausting a debris hit logs both scrap grants
- **WHEN** a laser hit both rolls a scrap on a later hit and exhausts the mineable debris tile
- **THEN** the log panel shows one `+2 SCR` entry for that hit

#### Scenario: A hit that yields nothing is not logged
- **WHEN** a laser hit yields nothing and the world is drawn
- **THEN** no log entry is added for that hit

#### Scenario: Newest yield is shown first
- **WHEN** a fuel yield is followed by an oxygen yield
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

### Requirement: Execution feedback cues with mining
While a turn executes, the canvas SHALL show a visible cue for each outcome: a blocked-move bump, a scan ring, a laser mining spark with a floating gain for each yielded resource, and the world-tick oxygen flash. Cues SHALL last for the duration of their phase and SHALL clear when the turn finishes.

#### Scenario: Blocked move shows a bump cue
- **WHEN** a queued move targets a debris tile
- **THEN** the ship nudges toward that tile and returns, and the debris tile is shown revealed with a flash

#### Scenario: Scan shows an expanding ring
- **WHEN** a queued Scan action executes
- **THEN** a ring expands outward over the eight neighbouring tiles

#### Scenario: Laser hit shows a mining cue
- **WHEN** a queued Laser action hits a mineable tile
- **THEN** a laser beam or spark plays on the targeted tile and, when the hit yields, a floating `+<amount>` gain appears in each yielded resource's colour: fuel and oxygen both float when both are yielded (and a `+1` scrap also floats when the hit exhausts an ice tile), a debris hit floats its `+1` or `+2` scrap, and oxygen is not floated when it rolled 0

#### Scenario: Mining whiff shows a cue
- **WHEN** a queued Laser action yields nothing
- **THEN** a laser cue plays on the targeted tile and no floating gain is shown

#### Scenario: Tick flashes the gauges
- **WHEN** the world tick phase runs
- **THEN** the oxygen gauge flashes as oxygen drops and the fuel gauge does not flash

#### Scenario: Cues clear after the turn
- **WHEN** the turn's execution finishes
- **THEN** no execution cue remains on screen
