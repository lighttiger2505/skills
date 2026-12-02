# skills

lighttiger2505's Claude Code skills.

## Install

Claude Code (plugin marketplace):

```
/plugin marketplace add lighttiger2505/skills
/plugin install lighttiger-skills@lighttiger-skills
```

Other agents:

```
npx skills@latest add lighttiger2505/skills
```

## Layout

```
.claude-plugin/   plugin.json / marketplace.json
skills/
  engineering/    coding-related skills
  productivity/   general workflow skills
docs/             design notes
scripts/          maintenance scripts
```

Each skill lives at `skills/<category>/<skill-name>/SKILL.md`.

## Adding a skill

1. Create `skills/<category>/<skill-name>/SKILL.md` with `name` and `description` frontmatter.
2. Add it to the list in this README.
3. Bump `version` in `.claude-plugin/plugin.json` and update `CHANGELOG.md`.

## Skills

| Skill | Category | Description |
| --- | --- | --- |
| `grilling` | productivity | Relentless interview to stress-test a plan, in rounds of questions |
| `grill-me` | productivity | User-invoked entry point for `grilling` |
| `handoff` | productivity | Compact the conversation into a handoff document |
| `grill-with-docs` | engineering | `grilling` + `domain-modeling` (not yet imported) |

## Credits

`grill-me`, `grilling`, `handoff` and `grill-with-docs` are imported from
[mattpocock/skills](https://github.com/mattpocock/skills) (MIT).
