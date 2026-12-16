---
paths:
  - "src/components/**"
  - "src/pages/**"
  - "**/*.tsx"
---

# Frontend rules (loaded only when working on UI files)

- Every data-driven view has **loading, empty, error and success** states.
- All user-visible strings go through i18n (`mn` and `en`); no hard-coded text.
- Accessibility: semantic HTML, labels on inputs, keyboard navigation, visible focus. Contrast is checked on the tokens (`ui-design-system.md`).
- Mobile-first; test at 360px width. Images have explicit size + `alt`.
- Prices formatted with the locale formatter (e.g. `Intl.NumberFormat('mn-MN', { style: 'currency', currency: 'MNT' })`).
- No business logic in components — use hooks/services.
- Tokens and shared components: follow `.agents/rules/ui-design-system.md`.
