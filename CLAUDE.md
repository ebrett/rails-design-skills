# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Repository purpose

`rails-design-skills` is a [Claude Code plugin marketplace](https://docs.anthropic.com/en/docs/claude-code/plugins) of skills for designing and building **Rails 8 + Hotwire** (Turbo / Stimulus) applications. The set of plugins grows over time as new areas of work are added.

```
.claude-plugin/
  marketplace.json
plugins/
  <plugin-name>/
    .claude-plugin/
      plugin.json
    skills/
      <skill-name>/
        SKILL.md
        references/    # optional: templates the skill copies into a target app
```

## Naming conventions

Names are lowercase-kebab, **without a vendor prefix**. A name must match exactly in every place that references it.

### Plugins

A plugin's name (e.g. `rails-design-system`) must match in:

1. The plugin folder: `plugins/<plugin-name>/`
2. The `name` field in `plugins/<plugin-name>/.claude-plugin/plugin.json`
3. The `name` and `source` fields of the marketplace entry in `.claude-plugin/marketplace.json`

`plugin.json` format:

```json
{
  "name": "<plugin-name>",
  "description": "<what the plugin does — one line>",
  "version": "1.0.0",
  "author": { "name": "ebrett", "url": "https://github.com/ebrett" },
  "homepage": "https://github.com/ebrett/rails-design-skills"
}
```

### Skills

A skill's name (e.g. `rails-design-system`) must match in:

1. The skill folder: `plugins/<plugin-name>/skills/<skill-name>/`
2. The `name` field in the YAML frontmatter of `SKILL.md`

`SKILL.md` frontmatter:

```yaml
---
name: <skill-name>
description: <what the skill does — one line>
user_invocable: true
---
```

## Adding a plugin

1. Create `plugins/<plugin-name>/.claude-plugin/plugin.json` and `plugins/<plugin-name>/skills/`.
2. Add a matching entry to the `plugins` array in `.claude-plugin/marketplace.json`.
3. Add at least one skill.

## Adding a skill

1. Create `plugins/<plugin-name>/skills/<skill-name>/SKILL.md` with the frontmatter above.
2. Add supporting files (references, templates, scripts) under the skill folder.

## Version bumping

When you edit any file under a `plugins/*/` directory, bump the patch version in that plugin's `plugin.json` (e.g. `1.0.1` → `1.0.2`). Bump once per commit cycle.

## House rules for skill content

- Target the Rails omakase stack first: `tailwindcss-rails` (v4), `importmap-rails`/`jsbundling`, `turbo-rails`, `stimulus-rails`, Propshaft, plain ERB. Don't assume Node/npm unless the skill explicitly detects a bundler.
- Behavior is Hotwire (Stimulus + Turbo), never React or inline `<script>` in scaffolded output.
- Markdown for skill docs; reserve HTML for what Markdown can't express.
