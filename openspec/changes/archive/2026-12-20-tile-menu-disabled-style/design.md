# Design

## Context

See `proposal.md` for motivation and `specs/tile-navigation/spec.md` for the required behavior.

`src/Main.elm` renders the tile action menu as an HTML overlay in `viewMenu` (`src/Main.elm:999`). Each button gets the shared `menuButtonStyle` (`src/Main.elm:987`), which sets `backgroundColor`, `color`, `cursor: pointer` and padding unconditionally. `Scan` carries `StyledAttr.disabled (List.length model.queue >= maxActions)` (`src/Main.elm:1021`), but those explicit styles override the browser's default disabled appearance, so the disabled button looks and points like an enabled one.

`elm-css` styles are plain inline declarations on the element; there is no selector syntax for `:disabled` in this codebase.

## Goals / Non-Goals

**Goals:**
- Disabled menu buttons look clearly unavailable (muted colors, `not-allowed` cursor).
- Enabled buttons keep their current look.
- Any menu option that becomes disabled later reuses the same style path.

**Non-Goals:**
- No change to menu behavior, messages, or `addAction` limit handling.
- No change to HUD buttons outside the menu overlay.
- No new options (moves, etc.) in the menu.

## Decisions

### Style takes the disabled flag
Change `menuButtonStyle : List Css.Style` to `menuButtonStyle : Bool -> List Css.Style`, where the `Bool` is `disabled`. When `True`, the function returns the base declarations with muted `backgroundColor`/`color` and `cursor: not-allowed`; when `False`, the current declarations. `menuButtons` lists each menu option with its label, message and `disabled` flag; `viewMenu` passes each option's flag to both `StyledAttr.disabled` and `menuButtonStyle` (for `Scan`: `List.length model.queue >= maxActions`).

Alternative considered: add a CSS class and a stylesheet rule in `index.html` targeting `button:disabled`. Rejected because all other styling in the menu lives in `menuButtonStyle`; splitting one button state into `index.html` adds a second place to keep in sync.

### Keep the HTML `disabled` attribute
`StyledAttr.disabled` stays as the behavioral guard (blocks clicks and keeps the button out of tab order). The visual style is additive, not a replacement.

## Risks / Trade-offs

- [Style and `disabled` condition drift] → both use the same `Bool` computed once in `viewMenu` and passed to the style and the attribute.
- [Disabled text too low-contrast to read] → use a muted grey that still contrasts with the dark menu background (`rgb 18 24 38`).

## Open Questions

None.
