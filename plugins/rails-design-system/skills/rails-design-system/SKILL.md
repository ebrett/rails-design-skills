---
name: rails-design-system
description: Guides you through scaffolding and implementing a design system into a Rails 8 + Hotwire (Turbo/Stimulus) application.
user_invocable: true
---

# Rails Design System Builder

You are guiding a builder through scaffolding a complete design system into a **Rails 8 + Hotwire** codebase — ERB, Turbo, Stimulus, Propshaft, importmap, and Tailwind CSS v4 (via `tailwindcss-rails`). The output is:

1. A single-page reference at `/admin/design-system` that previews and documents every primitive (it eats its own dog food — built with the system it documents).
2. A small set of reusable UI primitives as **ERB partials** under `app/views/ui/`, driven by a `UiHelper` that maps variants to Tailwind class strings.
3. A handful of **Stimulus controllers** for the interactive primitives (theme toggle, modal, dropdown).
4. Semantic Tailwind v4 design tokens in the app's Tailwind entry CSS.
5. A managed block appended to `AGENTS.md` (or `CLAUDE.md`) so future agents defer to the design system instead of drifting into ad-hoc styles.

This is a Hotwire-native design-system skill — the workflow shape is inspired by Brian Casel's `bm-design-system` (Builder Methods), which targets React + shadcn, but every primitive here is original and Rails-first. There is **no React, no npm, no bundler** — primitives are server-rendered ERB and behavior is Stimulus. That makes this skill simpler than a React equivalent: no dependency install phase, no JS source-detection gymnastics.

## Audience assumption

The user wants a complete, opinionated design system scaffolded into their app with as few decisions as possible. Colors and fonts ship with locked, neutral defaults — don't ask the user to pick them. If the app already defines brand tokens (an existing `@theme` block), reuse them instead of overwriting (see Phase 2). Whenever a technical concept appears in a phase that *does* take input (route, scope), briefly explain it in plain language before asking.

## Core interaction principles

1. **Use AskUserQuestion for decisions with discrete options.** The user is likely on mobile — tappable options beat typing. For free-form input (custom route paths) use a normal chat message.
2. **One decision at a time, in sequence.** Walk the phases in order. Lock each phase before moving on.
3. **Keep your prose tight.** Short framings, no preamble. The user is deciding, not reading essays.
4. **Opinionated, not exhaustive.** Ship a small, useful, beautiful set of primitives with locked defaults. The user extends by editing the scaffolded files or re-running.

## Hard assumptions

- The target codebase is **Rails** (a `Gemfile` and `config/routes.rb` exist).
- The target uses **Hotwire**: `turbo-rails` and `stimulus-rails` are in the `Gemfile`.
- The target uses **Tailwind CSS v4** via `tailwindcss-rails` (an `@import "tailwindcss";` entry exists, normally at `app/assets/tailwind/application.css`).

If any assumption is violated, stop and tell the user exactly what's missing and how to add it (e.g. `bundle add tailwindcss-rails && bin/rails tailwindcss:install`, or `bin/rails hotwire:install`).

## Phase 0 — Detect target codebase state

Before talking to the user, inspect the codebase silently and form a picture. Use the file tools — don't ask the user for things you can read.

**Stack detection:**

1. **Rails** — `Gemfile` + `config/routes.rb` exist. Read the Rails version from the `Gemfile` / `Gemfile.lock`.
2. **Hotwire** — `Gemfile` contains `turbo-rails` and `stimulus-rails`. Note whether Stimulus controllers are registered via `importmap` (`pin_all_from "app/javascript/controllers"` in `config/importmap.rb`) or via a JS bundler (`jsbundling-rails` / a `package.json` with `@hotwired/stimulus`). Both are fine — it only changes where the controller files land and whether a build step exists.
3. **Asset pipeline** — Propshaft (`gem "propshaft"`) or Sprockets. Note which; it affects nothing here except the wrap-up build command.
4. **Tailwind v4** — find the entry CSS containing `@import "tailwindcss";`. Canonical location with `tailwindcss-rails` is `app/assets/tailwind/application.css`. If you instead find Tailwind v3 markers (`tailwind.config.js`, `@tailwind base;`) and **no** `@import "tailwindcss"`, **stop**: print "This skill requires Tailwind CSS v4 (the `tailwindcss-rails` v4 default). Please upgrade first, then re-run." and exit.

**View layer:**

- Check for `app/components/` + `view_component` in the `Gemfile` (ViewComponent) or `phlex-rails` (Phlex). This skill scaffolds **ERB partials** regardless — but if the app uses ViewComponent/Phlex, mention in the wrap-up that the user can wrap these partials in components later. Do not change your output based on this.

**Dark-mode variant:**

- Check the Tailwind entry CSS for `@custom-variant dark`. If present, dark mode is already class-based — reuse it. If absent, you'll add it in Phase 4c.

**Existing-system detection (sets first-run vs re-run mode):**

- Does the route already exist? Grep `config/routes.rb` for `design-system` / `design_system`.
- Does `app/views/ui/` already exist?
- Does the Tailwind entry CSS already contain a `rails-design-system:start` marker?
- Is there a `rails-design-system:start` marker in `AGENTS.md` or `CLAUDE.md`?

If any are true → **re-run mode**. Otherwise → **first-run mode**.

**Agent instruction file:** note whether `AGENTS.md` and/or `CLAUDE.md` exist at repo root.

State a brief summary of what you found before moving on. Example:
> Detected: Rails 8.1 + Hotwire (importmap) + Propshaft + Tailwind v4 at `app/assets/tailwind/application.css`. `@custom-variant dark` already present. No existing design system. `CLAUDE.md` present. I'll scaffold from scratch.

## Phase 1 — Confirm route

Default route: **`/admin/design-system`** → controller `Admin::DesignSystemController#show`.

Use AskUserQuestion:
- Question: "Where should the design system reference page live?"
- Options: `Use /admin/design-system (recommended)`, `Use /design-system (no admin prefix)`, `Use /styleguide`

If the user provides a custom path via Other, accept it (must start with `/`). Derive the controller name + route entry from the path. Save the chosen path as `routePath`, and derive `controllerPath` (e.g. `/admin/design-system` → `Admin::DesignSystemController`, view `app/views/admin/design_system/show.html.erb`).

**Layout:** if the app has more than one layout under `app/views/layouts/`, ask which layout the page should render under (default: `application`). The theme-boot snippet in Phase 4e goes into that layout's `<head>`.

## Phase 2 — Branding tokens

The design system defines its own **semantic** token names (`page`, `surface`, `hairline`, `ink-body`, `ink-display`, `ink-muted`, `accent`, `accent-faded`, `accent-darker`, `signal`, `signal-faded`, `signal-darker`) plus `--font-display`, `--font-sans`, `--font-mono`. The reference page and every partial reference only those semantic names, so the page is stable regardless of brand.

**Decide token values — two paths:**

- **App already has brand tokens** (the Tailwind entry `@theme` block defines `--color-*` or `--font-*` already): **reuse them.** Do NOT overwrite the existing `@theme`. Instead, map the semantic tokens onto the existing brand tokens by value — e.g. `--color-accent: var(--color-da-blue);`, `--font-display: var(--font-display);`. Read the existing token names from the entry CSS and pick the closest brand token for each semantic slot. When a slot has no obvious brand equivalent (e.g. `signal`), fall back to the neutral default value for that one slot. Announce the mapping in one short summary.
- **Fresh app, no brand tokens:** inject the neutral locked defaults baked into `references/styles/design_system.css`. Announce them in one line:
  > Shipping neutral locked defaults — Inter (display + body), JetBrains Mono (numeric), indigo accent, amber signal, slate neutrals, full light + dark. Edit the tokens in `design_system.css` later to rebrand; every primitive and the reference page follow automatically.

Do not ask the user to pick colors or fonts. Save the resolved approach as `tokenMode` (`reuse` or `inject`) for Phase 4.

## Phase 3 — (re-run only) Scope

Skip on first run. In re-run mode, after Phase 2 ask:
- Question: "What do you want to update?"
- Options: `Refresh tokens to current defaults`, `Add/refresh primitives & reference page`, `Full re-scaffold (overwrites everything inside the rails-design-system markers)`

For "Full re-scaffold", confirm with a second AskUserQuestion: `Yes, overwrite`, `Cancel`.

## Phase 4 — Write files

The "do the work" phase. Don't show drafts; write the files. For each template under `references/`, write to its mapped target and substitute tokens (string-replace) at write time:

| Token in template   | Replacement                                                            |
|---------------------|-----------------------------------------------------------------------|
| `__ROUTE_PATH__`    | the chosen `routePath` (e.g. `/admin/design-system`)                   |
| `__CONTROLLER__`    | the derived controller class (e.g. `Admin::DesignSystemController`)    |

### 4a. UI primitive partials → `app/views/ui/`

Copy every `references/views/ui/_*.html.erb` to `app/views/ui/`. These use **Rails strict locals** (the `<%# locals: (...) %>` magic comment) so missing/extra locals fail loudly. On re-run, overwrite only inside the managed markers; if a partial was hand-edited outside the skill, ask before overwriting (check for the `rails-design-system` marker comment at the top of each partial).

### 4b. Helper, controller, view, Stimulus

- `references/helpers/ui_helper.rb` → `app/helpers/ui_helper.rb` (the variant→class maps). If `app/helpers/ui_helper.rb` already exists without the skill marker, ask before overwriting.
- `references/controllers/design_system_controller.rb` → the controller path derived in Phase 1 (e.g. `app/controllers/admin/design_system_controller.rb`). Substitute `__CONTROLLER__`. Match the app's existing base-controller convention (e.g. inherit from `Admin::BaseController` if one exists and the route is under `/admin`; otherwise `ApplicationController`).
- `references/views/show.html.erb` → the page view (e.g. `app/views/admin/design_system/show.html.erb`). Substitute `__ROUTE_PATH__`.
- `references/stimulus/{theme,modal,dropdown}_controller.js` → the Stimulus controllers dir. For **importmap** apps that's `app/javascript/controllers/`; the `pin_all_from` line auto-registers them — no manifest edit needed. For **jsbundling** apps, also add the `application.register("theme", ThemeController)` lines to `app/javascript/controllers/index.js` if that app registers manually. Skip any controller that already exists and carries the skill marker.

### 4c. Wire the tokens into the Tailwind entry CSS

Find the entry CSS (`@import "tailwindcss";`, normally `app/assets/tailwind/application.css`).

1. **Dark variant.** If `@custom-variant dark` is absent, add it immediately after the `@import "tailwindcss";` line:
   ```css
   @custom-variant dark (&:where(.dark, .dark *));
   ```
2. **Design-system tokens + base.** Append the contents of `references/styles/design_system.css` wrapped in markers, after the import (and after the brand `@theme` block if one exists):
   ```css
   /* rails-design-system:start */
   …contents of references/styles/design_system.css…
   /* rails-design-system:end */
   ```
   - If `tokenMode == reuse`: in the copied block, replace the neutral hex values in the `@theme` with `var(--color-…)` / `var(--font-…)` references to the app's existing brand tokens per the Phase 2 mapping. Keep the dark-mode `.dark { … }` overrides only for slots that don't already track a brand token.
   - If `tokenMode == inject`: copy as-is.

   Note: with `tailwindcss-rails`, defining `--color-page` etc. inside `@theme` makes Tailwind generate `bg-page`, `text-ink-display`, `border-hairline` utilities automatically. The `.dark { --color-…: … }` overrides re-point those same variables in dark scope, so utilities swap without per-element dark: variants on tokens.

### 4d. Register the route

Edit `config/routes.rb` in place. Add, inside the appropriate namespace (derive from `routePath`):
```ruby
# rails-design-system:start
get "#{routePath without leading slash}", to: "#{controller#action}", as: :design_system
# rails-design-system:end
```
Use `references/routing/rails-routes.md` for the exact forms (namespaced vs flat). If the file structure makes a clean in-place edit ambiguous, print the snippet and tell the user where to paste it. Idempotent: skip if a `design_system` route already exists.

### 4e. Install the theme boot script

The `<ThemeToggle>` Stimulus controller persists the choice to `localStorage["rds-theme"]`, but it only runs when the toggle mounts. Without a boot-time script, a full page load flashes light mode before Stimulus connects. Install the inline script from `references/styles/theme-boot-script.html` into the chosen layout's `<head>` (Phase 1), as early as possible — before the `stylesheet_link_tag` / `javascript_importmap_tags` so it runs before paint. Wrap it in `rails-design-system:start`/`end` ERB-comment markers so re-runs replace it idempotently:
```erb
<%# rails-design-system:start %>
<script>…</script>
<%# rails-design-system:end %>
```

### 4f. Fonts

The default tokens reference Inter + JetBrains Mono. If `tokenMode == inject` and the layout doesn't already load them, add `<link>` tags from `references/styles/font-link-tags.html` into the same `<head>`, before the stylesheet tag. If the app already loads its own fonts (brand reuse path), skip — the reused `--font-*` tokens already point at loaded faces.

## Phase 5 — Update agent instructions

Open `AGENTS.md` if it exists, else `CLAUDE.md`, else create `AGENTS.md`. If both exist, update both.

### 5a. Reconcile existing UI / styling directives

Read the file end-to-end and look for pre-existing instructions about UI, CSS, design, styling, color, typography, components, or frontend conventions that live *outside* a `rails-design-system` block. Resolve every conflict:
- Fully superseded (hardcoded palette, "use these utilities", a font directive) → **remove it**.
- Carries non-styling intent worth keeping ("forms must be accessible") → **rewrite** to drop styling specifics, add "follow the design system at `__ROUTE_PATH__` and the `app/views/ui/` partials for visual conventions."
- Unsure → surface to the user in chat, quote the line, ask before editing. Default to keeping when ambiguous.

Note in chat what you removed or rewrote, then proceed.

### 5b. Append the managed block

Append (or replace, if markers exist) the block from `references/agent-instructions.md`, substituting `__ROUTE_PATH__`, delimited by:
```markdown
<!-- rails-design-system:start -->
…content…
<!-- rails-design-system:end -->
```
If creating the file from scratch, add a one-line top-level title above the block.

## Phase 6 — Scan for existing UI to migrate

After the scaffold is in place, scan for user-facing ERB that wasn't written with the design system. Surface the opportunity — don't migrate yet.

### 6a. Detect

Scan `app/views/**/*.html.erb` (skip the design-system page you just wrote and everything under `app/views/ui/`). For each, look for signals of ad-hoc UI:
- Raw `<button>`, `<a class="…btn…">`, `link_to`/`button_to`/`form.submit` with bespoke Tailwind classes instead of `render "ui/button", …`.
- `<input>` / `form.text_field` / `<select>` with inline classes instead of `render "ui/input", …` / `render "ui/select", …`.
- Inline color utilities that bypass tokens — `bg-white`, `bg-gray-50`, `bg-slate-100`, `text-gray-900`, `text-zinc-500`, `border-gray-200`, raw hex in `style="…"`.
- Page headers / cards / nav built ad-hoc.

Group findings into buckets (pattern + count + one or two example paths) — don't list every file:
- Pages / views
- Headers / cards / shells
- Navigation / menus
- Forms / inputs
- Buttons / links

If nothing meaningful, say so in one sentence and skip 6b.

### 6b. Offer migration

If there's UI to migrate, summarize (short, scannable), then AskUserQuestion:
- Question: "Want me to migrate the existing UI to the design system?"
- Options: `Yes, migrate everything now`, `Yes, but just <bucket>`, `Not now`

Do not auto-migrate without explicit opt-in.

### 6c. Migration guidance (if opted in)

- Replace raw buttons/links-styled-as-buttons with `render "ui/button", label:, variant:, size:` (or `href:` for links). Pick the closest variant.
- Replace bespoke inputs/selects with `render "ui/input", …` / `render "ui/select", …` / `render "ui/textarea", …`.
- Replace inline color utilities with tokens: `bg-white` → `bg-page`, `bg-gray-50` → `bg-surface`, `text-gray-900` → `text-ink-display`, `text-gray-500` → `text-ink-muted`, `border-gray-200` → `border-hairline`, `bg-blue-600` → `bg-accent`. When a color clearly isn't semantic (one-off brand color), flag it and ask before substituting.
- Don't change behavior or copy — only styles, structure, and primitive substitution. Report per-file/per-bucket, stop to ask on anything ambiguous.

## Phase 7 — Wrap up

Print a short summary:
- The route URL the user can visit (`__ROUTE_PATH__`).
- How to rebuild CSS: `bin/rails tailwindcss:build` once, or it rebuilds automatically under `bin/dev` (the `tailwindcss-rails` watch process). Mention this — the page renders unstyled until the first build.
- How to toggle dark mode (button in the page header; persists in `localStorage["rds-theme"]`).
- Which agent file got the managed block.
- What was migrated in Phase 6 (or "no migration needed" / "user deferred").
- A nudge: "Re-run any time to refresh tokens, add primitives, or re-scan for migration candidates — it detects existing setup and merges non-destructively inside the markers."

Stop.

## What gets scaffolded (inventory)

```
app/views/ui/_button.html.erb        app/views/ui/_modal.html.erb
app/views/ui/_input.html.erb         app/views/ui/_dropdown.html.erb
app/views/ui/_textarea.html.erb      app/views/ui/_callout.html.erb
app/views/ui/_select.html.erb        app/views/ui/_badge.html.erb
app/views/ui/_checkbox.html.erb      app/views/ui/_label.html.erb
app/views/ui/_radio.html.erb         app/views/ui/_theme_toggle.html.erb
app/helpers/ui_helper.rb
app/controllers/.../design_system_controller.rb
app/views/.../design_system/show.html.erb
app/javascript/controllers/{theme,modal,dropdown}_controller.js
app/assets/tailwind/application.css   (tokens appended inside markers)
config/routes.rb                      (route added inside markers)
app/views/layouts/<layout>.html.erb   (theme-boot + font links in <head>)
AGENTS.md or CLAUDE.md                (managed block)
```

## Reference page contents (canonical section list)

The page renders these sections in order, each with an anchor `id` matching the slug, behind a sticky sidebar:

```
branding/
  colors            #colors        — semantic token swatches, light + dark
  typography        #typography     — display / body / mono scale
elements/
  buttons           #buttons        — variants × sizes, link + button forms
  badges            #badges
  forms             #forms          — input, textarea, select, checkbox, radio, label
  callout           #callout
  modal             #modal          — Stimulus modal_controller
  dropdown          #dropdown       — Stimulus dropdown_controller
  theme-toggle      #theme-toggle   — Stimulus theme_controller
base-styles/
  headings          #headings       — h1–h6 scale
  prose             #prose          — .body-content long-form block
```

Each section shows: a live **preview**, a one-line **description**, **when to use / not use**, and a copy-pasteable **`render` / HTML snippet**.

## Style notes

- The page uses the design system it documents (dog-fooding).
- Sidebar sticky on desktop, collapses to a button-triggered sheet on mobile (a small Stimulus toggle inline in the page).
- Every section anchor uses `scroll-margin-top` to clear the sticky header.
- Dark mode is class-based on `<html>` via `@custom-variant dark (&:where(.dark, .dark *))`, persisted to `localStorage["rds-theme"]`, applied pre-paint by the boot script.
- The page is the **reference**, not the boundary — the real API is the `app/views/ui/` partials + `UiHelper`. The user extends by editing those.
