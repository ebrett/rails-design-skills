## Design system

This app has a design system. **Defer to it for all UI — never invent ad-hoc styles, colors, or components.**

- **Live reference:** `__ROUTE_PATH__` (previews + usage for every primitive).
- **Primitives:** ERB partials in `app/views/ui/`. Use them instead of raw HTML elements:
  - Buttons / links-as-buttons → `render "ui/button", label:, variant:, size:, href:`
  - Inputs → `render "ui/input", …` · Textareas → `render "ui/textarea", …` · Selects → `render "ui/select", …`
  - Checkboxes → `render "ui/checkbox", …` · Radios → `render "ui/radio", …` · Labels → `render "ui/label", …`
  - Badges → `render "ui/badge", …` · Callouts → `render "ui/callout", …`
  - Modals → `render layout: "ui/modal", …` (native `<dialog>` + `modal_controller`)
  - Dropdowns → `render layout: "ui/dropdown", …` (`dropdown_controller`)
  - Theme toggle → `render "ui/theme_toggle"`
- **Variants live in Ruby:** `app/helpers/ui_helper.rb` maps variants/sizes → Tailwind class strings (`ui_button_classes`, `ui_badge_classes`, `ui_field_classes`, `ui_callout_classes`). Add or change variants there, not inline.
- **Colors come from semantic tokens, not raw Tailwind palette.** Use token utilities, never `gray-*`/`slate-*`/`blue-*` or hex:
  - Backgrounds: `bg-page`, `bg-surface` · Borders: `border-hairline`
  - Text: `text-ink-display` (headings/emphasis), `text-ink-body` (body), `text-ink-muted` (secondary)
  - Accent: `bg-accent` / `text-accent` / `bg-accent-faded` / `bg-accent-darker`
  - Signal (attention): `bg-signal` / `text-signal-darker` / `bg-signal-faded`
  - Tokens are defined in the Tailwind entry CSS and auto-swap in dark mode (class-based on `<html>`). Don't add `dark:` variants to token utilities — the token already handles it.
- **Fonts:** `font-display` (headings), `font-sans` (body, default), `font-mono` (numbers/code).
- **Interactivity is Stimulus + Turbo**, never inline `<script>` or React. Reuse the `theme`, `modal`, and `dropdown` controllers; add new behavior as new Stimulus controllers.
- **Extending the system:** add a new primitive as a partial in `app/views/ui/` + a variant map in `UiHelper`, then add a section to the `__ROUTE_PATH__` reference page so it stays documented.
- After changing tokens or classes, rebuild CSS (`bin/rails tailwindcss:build`, or it's automatic under `bin/dev`).
