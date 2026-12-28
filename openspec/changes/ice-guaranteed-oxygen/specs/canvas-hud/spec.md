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
- **WHEN** a laser hit on ice has no room for oxygen in the tank (oxygen already at its maximum)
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
