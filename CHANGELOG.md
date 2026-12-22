# Changelog

## Unreleased

- `lazy-plan`: Prefer a review-and-fix loop skill (e.g. `/review-fix-loop`) when available, using it in place of the separate review and review-response steps.
- `lazy-plan`: After implementation, create a PR, review it, and address the review findings (fix, test, push to the same PR; explain findings left unfixed). Prefer the project's existing PR-creation / review skills; fall back to `gh pr create` and `code-review`. PR creation is listed in the plan so plan approval covers the push.
- `lazy-plan`: Add a skill that combines `grilling` and `ponytail` (ultra) for planning: question the request, recommend the smallest complete option, and summarize the plan as do / don't / provisional / risks.
- `ponytail`: Import from DietrichGebert/ponytail (MIT) and translate into Japanese. Add Japanese trigger phrases to the description.
- `setup-sbx-notify`: Notify on `Stop` only when the work is really done. Skip when `stop_hook_active` is true or when the Stop input lists in-flight `background_tasks` or scheduled `session_crons` (background agents, `/loop`, `ScheduleWakeup`), so mid-work turn ends no longer notify.

- `setup-tasklist`, `setup-sbx-notify`: Move from `productivity` to a new `setup` category.
- `grilling`: After the user confirms the closing summary, proceed to the requested work in the same turn instead of stopping.
- `grilling`: Allow up to 3 independent questions per AskUserQuestion call instead of strictly one at a time; dependent questions still wait for the earlier answer.
- `grill-me`: Remove the skill; invoke `grilling` directly.
- `setup-sbx-notify`: Add a skill that installs a notify hook into the Claude Code inside an sbx container. It emits OSC 777 (wrapped in tmux passthrough) plus a bell to the `claude` pts on `Stop` and `Notification`, and appends the hooks to `~/.claude/settings.json` with `jq` without removing `sbx-claude-hook`.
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
