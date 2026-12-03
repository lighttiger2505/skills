---
name: setup-tasklist
description: 今いるプロジェクトだけで、自分だけに Claude Code のタスクツール(TaskCreate / TaskUpdate)を有効にし、作業を自動でタスクとして記録させる。`.claude/settings.local.json` に `CLAUDE_CODE_ENABLE_TODO_TOOLS=1` を入れ、`CLAUDE.local.md` にタスク自動記録の指示を書き込む。どちらもコミットされない個人用ファイルなので、チームやほかのプロジェクトには影響しない。「TODO ツールを有効にして」「タスクツールを使えるようにして」「サイドバーで進捗を見たい」「sbx でタスクリストが出ない」「タスクを自動で記録させたい」などと頼まれたときに使う。
---

# setup-tasklist

sbx のコンテナでは、kits や sbxenv で設定すると全プロジェクト・全ユーザーに効いてしまう。このスキルは、**今のプロジェクトの、自分の個人用ファイルだけ**を書き換えてタスクツールを有効にする。

## 手順

### 1. セットアップスクリプトを実行する

プロジェクトのルート(ふつうは git のトップレベル)で実行する:

```bash
python3 <このスキルのディレクトリ>/scripts/setup.py
```

引数でプロジェクトのルートを指定することもできる。スクリプトは何度実行しても同じ結果になる。行うのは次の 3 つ:

| ファイル | 変更内容 |
| --- | --- |
| `.claude/settings.local.json` | `env.CLAUDE_CODE_ENABLE_TODO_TOOLS` を `"1"` にする。ほかのキーはそのまま残す |
| `CLAUDE.local.md` | [task-tracking.md](task-tracking.md) の内容をマーカーで囲んで追記する。すでにあれば差し替える |
| `.git/info/exclude` | 上の 2 ファイルを登録して、誤ってコミットされないようにする |

`.gitignore` ではなく `.git/info/exclude` を使うのは、`.gitignore` 自体がコミットされてチームに影響するため。

`settings.local.json` が JSON として壊れている場合、スクリプトは何も書かずにエラーで止まる。その場合は勝手に直さず、内容をユーザーに見せてどう直すか確認する。

### 2. 結果を伝える

スクリプトの出力(`updated` / `unchanged` / `WARNING`)をそのまま要約して伝える。`WARNING` で、どちらかのファイルがすでに git で追跡されていると出た場合は、それがチームに共有されてしまうことを伝える。

最後に、**Claude Code の再起動が必要**なことを必ず伝える。`env` の設定はセッション開始時にしか読み込まれないので、今のセッションではタスクツールはまだ使えない。`/exit` してから、もう一度 `claude` を起動してもらう(sbx なら `sbx run` などでもう一度接続する)。

## 元に戻すとき

ユーザーに頼まれたら、次を行う:

- `.claude/settings.local.json` から `env.CLAUDE_CODE_ENABLE_TODO_TOOLS` を削除する(`env` が空になったら `env` ごと削除する)
- `CLAUDE.local.md` の `<!-- setup-tasklist:start -->` から `<!-- setup-tasklist:end -->` までを削除する(ファイルが空になったら削除する)
