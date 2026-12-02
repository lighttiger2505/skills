# Changelog

## Unreleased

- `grilling`: Define "frontier" before using it and remove the duplicated round instruction.
- `grilling`: Ask one question at a time via AskUserQuestion instead of batching the whole frontier per round.
- `grilling`: Add an explicit closing step (decision summary + confirmation) and an early-exit rule (provisional decisions are marked).
- `grilling`: Add Japanese trigger phrases to the description.
- `grilling`: Make the skill Claude Code only; remove `agents/openai.yaml`.
- `grill-me`, `grill-with-docs`: Remove `agents/openai.yaml` (they depend on `grilling`, which is now Claude Code only). README notes the grill skills are Claude Code only.

## 0.1.0

- Initial repository structure.
- Import `grill-me`, `grilling`, `handoff`, `grill-with-docs`, `domain-modeling` from mattpocock/skills.
