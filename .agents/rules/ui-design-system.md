# UI design system

Apply when building or changing user interface. Per-view requirements (states, i18n, accessibility baseline) are in `.claude/rules/frontend.md`; this file covers the shared system those views are built from.

## Tokens are the source of truth
- Colour, spacing, type, radius, shadow, motion, z-index and breakpoints are defined once, in the project's token file (theme, CSS variables or `tokens.json`).
- Components consume tokens. No raw hex values, no one-off pixel values, no new font sizes in a component.
- Name tokens by purpose, not appearance: `color-text-danger`, not `red-500`. Themes such as dark mode change token values, never component code.
- If the design lives in a design tool, token and component names match between the tool and the code.

## Components
- Reuse before you create. Search the existing components first; extend one with a variant before writing a second one that looks almost the same.
- Layers, lowest first: tokens → primitives (Button, Input) → composites (FormField, Modal) → feature and page components. A lower layer never imports a higher one.
- Variants are a closed list (`size: sm | md | lg`), not free-form style props. An inline override needed twice is a missing variant.
- Promote a component to the shared set on its second or third real use, not in anticipation.
- No business logic or data fetching inside shared components.

## A shared component is done when it has
- [ ] A small, typed API with sensible defaults
- [ ] Every state: default, hover, focus, active, disabled, loading, error
- [ ] Keyboard operation, a visible focus ring, and a name a screen reader announces
- [ ] Behaviour at the narrowest supported width, and with long or translated text
- [ ] Respect for `prefers-reduced-motion`; touch targets of at least 44px
- [ ] A usage example where the project keeps them (stories or docs)

## Changing the system
- A token or shared component is a public API. Changing one follows the plan step in `AGENTS.md` §3.
- Find every usage before changing it, and check the affected screens in each theme and at mobile width.
- Deprecate first, remove later. Renaming a token or prop is a migration, not an edit.
- Do not add a second UI library, icon set or styling approach without approval.

## Verify by looking
- Code that compiles says nothing about how it looks. Run the app and look at the changed states, or say plainly that you did not.
- Use the project's visual tests or component explorer if it has them.
