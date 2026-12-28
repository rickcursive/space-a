# Spec Delta

## MODIFIED Requirements

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the scrap held, the turn counter, the game status, the queued actions with remaining slots and an Undo button, the four numbered ability slots of the ability bar, a `BUILD` control and a prominent red Submit button. The N/E/S/W/Scan buttons SHALL NOT be drawn. Text SHALL use a pixel bitmap font. The queue slots, remaining slot count and reachable budget SHALL follow the ship's current action limit (base 4 plus any action slots upgrade). In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall) as touch targets. While the starting dialogue is active, the HUD bar SHALL instead draw the dialogue box with the normal HUD controls hidden. While build mode is active the ability slot row SHALL be replaced by the builder HUD's part catalogue row and controls as defined by the freighter-build capability.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, scrap gained or spent, queued action, turn resolved, status change, upgrade bought)
- **THEN** the HUD reflects the new fuel, oxygen, their maxima, scrap, turn, status, queue and remaining slots

#### Scenario: HUD shows the ability bar and round red Submit button
- **WHEN** the playing HUD is drawn
- **THEN** the ability slots `1` to `4` are drawn with slot `1` showing the Scan icon, the Submit button is drawn as a round red button with a submit arrow symbol instead of text, and the Undo button sits beside the queue slots

#### Scenario: HUD shows the BUILD control
- **WHEN** the playing cockpit HUD is drawn
- **THEN** a `BUILD` control is drawn in the HUD, enabled when the queue is empty, nothing is executing, the dialogue is finished and the tutorial is not running, and drawn disabled otherwise

#### Scenario: HUD shows upgraded queue slots
- **WHEN** the ship's action limit is 5 or 6 because of action slots upgrades
- **THEN** the HUD queue draws 5 or 6 slots respectively and the remaining slot count matches the upgraded limit

#### Scenario: Status is visible when the game ends
- **WHEN** the game status becomes lost
- **THEN** the HUD displays the corresponding end status text

#### Scenario: Narrow layout uses larger touch controls
- **WHEN** the window width is below 720 px
- **THEN** the HUD bar is 88 logical px tall and its ability slots, Undo and Submit buttons are 24 logical px tall, wrapping onto another row if they do not fit the width

#### Scenario: Dialogue replaces the HUD controls
- **WHEN** the starting dialogue is active
- **THEN** the HUD bar draws the dialogue text box in place of the fuel, oxygen, scrap, turn, queue, ability bar and Submit button

#### Scenario: Dialogue text fits the bar
- **WHEN** the dialogue is drawn in the wide or the narrow HUD bar
- **THEN** the dialogue lines and prompt are drawn inside the HUD bar with the pixel bitmap font, including the punctuation glyphs used by the dialogue text

#### Scenario: HUD controls return after the dialogue
- **WHEN** the starting dialogue ends
- **THEN** the HUD bar draws the normal fuel, oxygen, scrap, turn, queue, ability slots, Undo, Submit and BUILD controls again

### Requirement: Pickup log overlay on the left of the world
While the world is drawn, the canvas SHALL draw a pickup log panel in the bottom-left corner of the world area, sitting just above the HUD bar, in the same pixel-art panel style and bitmap font as the minimap, listing recent mining yields newest first, each as a resource icon followed by its gain: `<fuel icon> +<amount>` in the fuel colour, `<oxygen icon> +<amount>` in the oxygen colour or `<scrap icon> +<amount>` in the scrap colour, where the amount is the scrap, fuel or oxygen the hit granted (a debris hit can grant 2 scrap). A hit that yields both fuel and oxygen SHALL log both entries. The panel SHALL be display only, with no pointer hit area, and SHALL NOT change the HUD bar layout.

#### Scenario: Fuel yield appears in the log
- **WHEN** a laser hit on ice yields fuel and the world is drawn
- **THEN** the log panel in the bottom-left corner of the world area, just above the HUD bar, shows a fuel entry drawn as the fuel icon followed by `+<amount>` in the fuel colour

#### Scenario: Oxygen yield appears in the log
- **WHEN** a laser hit on ice yields at least 1 oxygen and the world is drawn
- **THEN** the log panel shows an oxygen entry drawn as the oxygen icon followed by `+<amount>` in the oxygen colour

#### Scenario: An ice hit yielding both logs two entries
- **WHEN** a laser hit on ice yields both fuel and oxygen and the world is drawn
- **THEN** the log panel shows a fuel entry and an oxygen entry for that hit, both with their own amounts, and an exhausting ice hit also logs a scrap entry with `+1`

#### Scenario: A zero oxygen roll is not logged
- **WHEN** a laser hit on ice has no room for oxygen in the tank (oxygen already at its maximum)
- **THEN** only the fuel entry is added for that hit and no oxygen entry appears

#### Scenario: Scrap yield appears in the log
- **WHEN** a laser hit on mineable debris yields scrap, or a laser hit exhausts an ice tile, and the world is drawn
- **THEN** the log panel shows a scrap entry drawn as the scrap icon followed by `+<amount>` in the scrap colour, with the amount the hit granted

#### Scenario: Exhausting a debris hit logs both scrap grants
- **WHEN** a laser hit both rolls a scrap on a later hit and exhausts the mineable debris tile
- **THEN** the log panel shows one scrap entry with `+2` for that hit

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

### Requirement: Cockpit dims around the highlighted control
When a tutorial cue is active the canvas SHALL dim the whole frame except the highlighted cockpit control (queue bar, O2 bar, fuel bar or Submit button), keeping that control bright, and SHALL draw the cue's outline blinking for 3 seconds before the explanation appears in the dialogue box.

#### Scenario: Dimming leaves the control bright
- **WHEN** a cue is active on the queue bar, O2 bar, fuel bar or Submit button
- **THEN** everything except that control is dimmed and the control itself is drawn undimmed and outlined

#### Scenario: Cue ends when the dialogue closes
- **WHEN** the player dismisses the cue's dialogue
- **THEN** the dimming disappears and the tutorial view returns with the revealed cockpit parts

#### Scenario: Resource cue outline covers the icon and value
- **WHEN** the O2, fuel or scrap cue is active
- **THEN** the highlighted rectangle spans that resource's icon, its gauge (for fuel and oxygen) and its number, and not the neighbouring controls

## ADDED Requirements

### Requirement: Resource quantities are drawn with their icons
Every cockpit quantity of a resource SHALL be drawn as the resource's pixel-art icon followed by its number, matching the station screen, the price pills and the part catalogue: the fuel gauge is preceded by the fuel icon, the oxygen gauge by the oxygen icon, and the scrap count by the scrap icon, with no `FUEL`, `O2` or `SCR` label text in the cockpit. The turn counter SHALL keep the text label `TURN`. The icons SHALL use the same shapes and colour families as the world sprites, drawn small enough to fit the cockpit top row.

#### Scenario: Cockpit shows resource icons instead of words
- **WHEN** the playing cockpit HUD is drawn
- **THEN** the fuel gauge, oxygen gauge and scrap count each have their resource icon beside the number and no `FUEL`, `O2` or `SCR` text label is drawn

#### Scenario: Turn counter keeps its word
- **WHEN** the playing cockpit HUD is drawn
- **THEN** the turn counter is drawn as `TURN` followed by its number

#### Scenario: Cockpit fits the narrow layout with icons
- **WHEN** the window width is below 720 px and the playing cockpit HUD is drawn
- **THEN** the resource icons, gauges and numbers stay inside the HUD bar without overlapping each other or the controls

### Requirement: Prose surfaces name resources in words
Prose surfaces (the starting dialogue, tutorial cue dialogues and the how-to-play panel) SHALL keep naming the resources in words and SHALL NOT place resource icons inline in sentences. The how-to-play panel's legend row is the only place icons and words sit side by side.

#### Scenario: Dialogues keep the resource words
- **WHEN** a tutorial cue dialogue or the starting dialogue is drawn
- **THEN** the resource names are written in words with no resource icon inline in the sentence
