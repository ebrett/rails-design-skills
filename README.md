# rails-design-skills

Claude Code skills for designing and building **Rails 8 + Hotwire** (Turbo / Stimulus) applications.

This is a [Claude Code plugin marketplace](https://docs.anthropic.com/en/docs/claude-code/plugins). Add it once, then install the skills you want.

## Install

```bash
# In Claude Code
/plugin marketplace add ebrett/rails-design-skills
/plugin install rails-design-system
```

Or point at a local checkout during development:

```bash
/plugin marketplace add /path/to/rails-design-skills
```

## Skills

### `rails-design-system`

Scaffolds an opinionated, Hotwire-native design system into a Rails 8 app and keeps future agents on-brand:

- **UI primitives as ERB partials** under `app/views/ui/` (button, input, textarea, select, checkbox, radio, label, badge, callout, modal, dropdown, theme toggle), driven by a `UiHelper` that maps variants → Tailwind classes (the `class-variance-authority` idea, in Ruby, via Rails' built-in `class_names`).
- **Stimulus controllers** for the interactive primitives (theme toggle, native-`<dialog>` modal, dropdown) — no React, no npm, no bundler.
- **Tailwind v4 semantic tokens** (`page`, `surface`, `ink-display`, `accent`, `signal`, …) with class-based dark mode. If your app already defines brand tokens, it reuses them instead of overwriting.
- **A living reference page** at `/admin/design-system` that documents every primitive and dog-foods the system.
- **A managed `AGENTS.md` / `CLAUDE.md` block** so future agents defer to the design system instead of inventing ad-hoc styles.

Designed for the Rails omakase stack: `tailwindcss-rails` (v4), `importmap-rails` or `jsbundling`, `turbo-rails`, `stimulus-rails`, Propshaft, and plain ERB. ViewComponent/Phlex apps work too — the partials can be wrapped later.

## Repo layout

```
.claude-plugin/marketplace.json   ← marketplace manifest
plugins/
  rails-design-system/
    .claude-plugin/plugin.json
    skills/rails-design-system/
      SKILL.md                    ← the workflow
      references/                 ← templates the skill copies into your app
```

## Credit

The workflow shape — scaffold a design system, generate a living reference page, and write a managed agent-instructions block — is inspired by Brian Casel's [`bm-design-system`](https://buildermethods.com) (Builder Methods), which targets React + shadcn. Everything here is original and Rails-first.

## License

[MIT](./LICENSE) © ebrett
