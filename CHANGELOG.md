# Changelog

## Unreleased

- `setup-tasklist`: Add a skill that enables Claude Code task tools for the current user in the current project only, by setting `CLAUDE_CODE_ENABLE_TODO_TOOLS` in `.claude/settings.local.json` and adding task-tracking instructions to `CLAUDE.local.md` (both excluded via `.git/info/exclude`).
- `debrief`: Add a skill that writes the current session up as a handoff doc, design doc, or domain model in `.scratch/`, and hands it to the host via `sbx cp` when running in sbx clone mode.
- `grilling`: Define "frontier" before using it and remove the duplicated round instruction.
- `grilling`: Ask one question at a time via AskUserQuestion instead of batching the whole frontier per round.
- `grilling`: Add an explicit closing step (decision summary + confirmation) and an early-exit rule (provisional decisions are marked).
- `grilling`: Add Japanese trigger phrases to the description.
- `grilling`: Make the skill Claude Code only; remove `agents/openai.yaml`.
- `grill-me`, `grill-with-docs`: Remove `agents/openai.yaml` (they depend on `grilling`, which is now Claude Code only). README notes the grill skills are Claude Code only.

## 0.1.0

- Initial repository structure.
- Import `grill-me`, `grilling`, `handoff`, `grill-with-docs`, `domain-modeling` from mattpocock/skills.
