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

`grilling` / `grill-with-docs` / `lazy-plan` は AskUserQuestion を使うため Claude Code 専用。他のエージェントでは動かない。

## Layout

```
.claude-plugin/   plugin.json / marketplace.json
skills/
  engineering/    coding-related skills
  productivity/   general workflow skills
  setup/          environment setup skills (sbx, Claude Code settings)
docs/             design notes
scripts/          maintenance scripts
```

各スキルは `skills/<category>/<skill-name>/SKILL.md` に置く。

## Adding a skill

1. Create `skills/<category>/<skill-name>/SKILL.md` with `name` and `description` frontmatter.
2. Add it to the list in this README.
3. Bump `version` in `.claude-plugin/plugin.json` and update `CHANGELOG.md`.

## Skills

| Skill | Category | Description |
| --- | --- | --- |
| `grilling` | productivity | 計画を徹底的に問い詰めるインタビュー |
| `handoff` | productivity | 会話をハンドオフ文書に圧縮する |
| `debrief` | productivity | セッションの内容をハンドオフ文書 / Design Doc / ドメインモデルのいずれかにまとめ、sbx のモードに応じてホストへ渡す |
| `setup-tasklist` | setup | 今のプロジェクトで自分だけにタスクツールを有効にし、作業を自動でタスク記録させる(`settings.local.json` + `CLAUDE.local.md`) |
| `setup-sbx-notify` | setup | sbx コンテナ内の Claude Code に、完了・入力待ちを端末へ通知するフック(OSC 777 + ベル)を入れる |
| `domain-modeling` | engineering | ドメインモデル(用語集・ADR)を構築して磨き上げる |
| `grill-with-docs` | engineering | `grilling` + `domain-modeling` |
| `lazy-plan` | engineering | `grilling` + `ponytail`(ultra)。依頼を疑い、最小で完全な計画を質問で固め、実装後は PR 作成・レビュー・レビュー対応まで行う |
| `ponytail` | engineering | 怠け者のシニア開発者モード。タスクを解決する最小の変更と簡潔な返答を出す(lite / full / ultra) |

## Credits

`grill-me`, `grilling`, `handoff`, `domain-modeling` and `grill-with-docs` are imported from
[mattpocock/skills](https://github.com/mattpocock/skills) (MIT) and translated into Japanese.

`ponytail` is imported from [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT) and translated into Japanese.
