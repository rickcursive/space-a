# Spec Delta

## MODIFIED Requirements

### Requirement: Tile kinds are visually distinct
Each revealed world tile SHALL be drawn so its kind is recognizable from its shape and colour, not only its flat fill.

#### Scenario: Debris reads as a rock
- **WHEN** a debris tile is revealed on the canvas
- **THEN** it is drawn as a rock cluster with a notched silhouette and shading, distinct from an empty tile and from any path highlight

#### Scenario: Debris variants vary by position
- **WHEN** several debris tiles are revealed next to each other
- **THEN** the rock variant is chosen deterministically from each tile's world coordinate, so neighbouring rocks are not all identical

## ADDED Requirements

### Requirement: Debris tile rendering
Debris SHALL be rendered as a jagged rock cluster with a notched silhouette, a dark base, and light/dark tones plus an outline, and SHALL vary between a small number of rock variants chosen from the tile's world coordinate so adjacent debris does not look identical. Debris SHALL NOT be drawn as a plain flat-coloured square that resembles an overlay highlight.

#### Scenario: Debris is drawn as a shaded rock
- **WHEN** a debris tile is revealed on the canvas
- **THEN** it is drawn on a dark base with light and dark tones and a 1px outline, with a silhouette that does not fill the whole tile square

#### Scenario: Adjacent debris uses different rock variants
- **WHEN** several debris tiles are revealed next to each other
- **THEN** their rock variants differ deterministically from each tile's world coordinate

### Requirement: Salvage tile sprites
Fuel and oxygen salvage tiles SHALL each be drawn as a pixel-art sprite with a notched silhouette, a dark tile base and shaded tones rather than a flat coloured square: oxygen as a cluster of gas bubbles and fuel as a canister.

#### Scenario: Oxygen reads as a bubble cluster
- **WHEN** an oxygen salvage tile is revealed on the canvas
- **THEN** it is drawn as a cluster of gas bubbles in cyan tones on a dark tile base, distinct from a flat fill, from debris and from a path highlight

#### Scenario: Fuel reads as a canister
- **WHEN** a fuel salvage tile is revealed on the canvas
- **THEN** it is drawn as a canister in amber tones on a dark tile base, distinct from a flat fill, from debris, from oxygen and from a path highlight
