# Spec Delta

## MODIFIED Requirements

### Requirement: Map opens from the minimap or the M key
While the game is playing, no dialogue is active, no turn is executing and the escape menu is closed, tapping the minimap or pressing `M` SHALL open the full map overlay. Opening the map SHALL NOT change the ship, queue, resources, turn, visibility or world state, SHALL NOT tick the world and SHALL be allowed during the tutorial. The minimap tap and `M` SHALL be ignored during a dialogue, while a turn is executing, while the escape menu is open and on the title, help, station and result screens.

#### Scenario: Tap the minimap opens the map
- **WHEN** the game is playing and the player clicks or taps the minimap
- **THEN** the full map overlay opens and no world tile is tapped, no path is queued and no HUD control is activated

#### Scenario: M opens the map
- **WHEN** the game is playing and the player presses `M`
- **THEN** the full map overlay opens

#### Scenario: Opening the map does not change the game
- **WHEN** the player opens the map while playing
- **THEN** ship, queue, fuel, oxygen, parts, turn, known tiles and status are unchanged

#### Scenario: Map is allowed during the tutorial
- **WHEN** a tutorial step is active and the player presses `M`
- **THEN** the full map overlay opens and the tutorial step, queue and cue are unchanged

#### Scenario: Map does not open during a dialogue or execution
- **WHEN** the starting dialogue is active or a turn is executing and the player taps the minimap or presses `M`
- **THEN** the map stays closed

#### Scenario: Map does not open while the escape menu is open
- **WHEN** the escape menu is open and the player taps the minimap or presses `M`
- **THEN** the map stays closed and the escape menu stays open

#### Scenario: Map key and minimap tap are ignored on other screens
- **WHEN** the title, help, station or result screen is shown and the player presses `M` or taps where the minimap would be
- **THEN** the map does not open and the screen state does not change
