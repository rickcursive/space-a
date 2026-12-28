## MODIFIED Requirements

### Requirement: Map and world share fog-honest tile codes
The minimap, the full map and the world tile view SHALL derive tile visibility and kind from one shared fog-honest rule, so a tile that is known has the same kind in all three views and a tile that is unseen in the world is unseen in the map. No separate map visibility state SHALL be stored or saved. Known freighter parts placed by the player SHALL be part of the shared tile kinds and SHALL be drawn on the minimap and full map with a freighter part tile kind distinct from empty, debris, mineable debris, ice, station and unseen space.

#### Scenario: Known tile has the same kind everywhere
- **WHEN** a tile is in the known set
- **THEN** its world tile code, minimap code and full map code describe the same kind, with collected salvage as empty, the station on its footprint and placed freighter parts as freighter part tiles

#### Scenario: Unseen tile stays unseen everywhere
- **WHEN** a tile is not in the known set
- **THEN** it is unseen in the world view, the minimap and the full map

#### Scenario: Map state is not persisted
- **WHEN** a run is saved and restored
- **THEN** the saved data contains no map data and the restored map reflects the restored known, collected, station, cleared and placed freighter state

#### Scenario: Placed freighter parts show on both maps
- **WHEN** freighter parts have been placed on known tiles
- **THEN** the minimap and the full map draw each known placed part as a freighter part tile and no unseen tile is drawn as a part
