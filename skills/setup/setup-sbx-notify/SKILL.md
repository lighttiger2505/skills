---
name: setup-sbx-notify
description: sbx(Docker Sandboxes)のコンテナ内で動く Claude Code に、完了時と入力待ち(権限確認など)のときに端末へ通知を出すフックを入れる。OSC 777 を tmux passthrough で包んで出し(ghostty が macOS 通知を出す)、続けてベルを鳴らす(tmux のペイン色が変わる)。`~/.claude/settings.json` に `jq` でフックを追記し、sbx 標準の `sbx-claude-hook` は残す。「sbx で通知が来ない」「サンドボックスの Claude が終わったら知らせて」「入力待ちを通知して」「コンテナで通知を設定して」「新しいサンドボックスに通知を入れて」などと頼まれたとき、またサンドボックスを作り直したあとに使う。
---

# setup-sbx-notify

sbx コンテナの `~/.claude/settings.json` は sbx が生成するので、ホストの dotfiles に書いたフックはコンテナでは効かない。このスキルは、**コンテナ側**にスクリプトを置いてフックを追記する。サンドボックスを作り直したら、もう一度実行する。

ホスト側の準備(ghostty の通知、tmux の `allow-passthrough on` と `alert-bell` フック)はこのスキルの対象外。ホストの設定には触らない。

## 手順

### 1. セットアップスクリプトを実行する

```bash
bash <このスキルのディレクトリ>/scripts/setup.sh
```

何度実行しても同じ結果になる。行うのは次の 2 つ:

| 対象 | 変更内容 |
| --- | --- |
| `~/.claude/sbx-notify/notify-tty.sh` | 同梱の [scripts/notify-tty.sh](scripts/notify-tty.sh) をコピーする。スキルのパスはプラグインのバージョンで変わるので、参照せずにコピーする |
| `~/.claude/settings.json` | `hooks.Stop` と `hooks.Notification` に `notify-tty.sh` を呼ぶエントリを足す。`notify-tty.sh` を含むフックがすでにあれば足さない。既存のエントリ(`sbx-claude-hook` など)はそのまま残す |

通知するのは「作業が本当に終わったとき」と「ユーザーの操作が要るとき」だけ。`Stop` は、フック入力の `background_tasks`(実行中のバックグラウンド作業)か `session_crons`(`/loop` や `ScheduleWakeup` の予約)が空でないとき、または `stop_hook_active` が true のときは通知しない。どれも、あとで Claude がまた動き出す途中の一時停止だから。これらのフィールドがない古い Claude Code では、毎回通知する。

`Notification` の matcher は `permission_prompt|elicitation_dialog|elicitation_url_dialog|agent_needs_input`。`idle_prompt` は外してある。`Stop` の直後に同じ待ち状態をもう一度知らせるだけになるため。

`settings.json` が JSON として壊れている場合、スクリプトは何も書かずにエラーで止まる。その場合は勝手に直さず、内容をユーザーに見せてどう直すか確認する。

### 2. 端末に届くか確かめる

```bash
echo '{}' | ~/.claude/sbx-notify/notify-tty.sh test
```

フックやこの Bash ツールには制御端末がない(`/dev/tty` が開けない)。そのためスクリプトは親プロセスをたどり、`/dev/pts/*` を開いている `claude` 本体の端末に書き込む。うまくいけば、ユーザーの画面に macOS 通知が出る。

ユーザーには、通知が見えたかを聞く。ペイン色の変化は、**別の tmux ウィンドウを表示しているとき**にしか起きない(表示中のウィンドウのベルでは `alert-bell` が発火しない)。完了時の確認は、次のように頼む: 何か短い作業を頼んでから別のウィンドウに切り替え、完了したときに通知とペイン色の変化が両方起きるか見る。

### 3. 結果を伝える

スクリプトの出力(`updated` / `unchanged` / `ERROR`)を要約して伝える。`settings.json` を外から書き換えたフックは、今のセッションにすぐ反映されないことがある。通知が来なければ、`/hooks` で確かめるか、Claude Code を起動し直してもらう。

## 通知が来ないとき

- ペイン色は変わるが macOS 通知が出ない → まず、macOS の「システム設定 → 通知 → Ghostty」で通知が許可されているか確かめてもらう(実際にオフになっていたことがある)。切り分けには、ホストの tmux の外で `sleep 5; printf '\e]777;notify;Test;Hello\a'` を実行し、ほかのアプリに切り替えて待ってもらう。これで出るなら、ホストの tmux で `allow-passthrough` が `on` になっているかを確かめる。
- tmux を使っていない → `settings.json` のフックのコマンドの前に `SBX_NOTIFY_PASSTHROUGH=0` を付ける(passthrough で包まずに出す)。
- 何も起きない → `SBX_NOTIFY_TTY=/dev/stdout` を付けて手動で実行し、出力されるバイト列を `od -c` で確認する。

## 元に戻すとき

ユーザーに頼まれたら、`~/.claude/settings.json` の `hooks.Stop` と `hooks.Notification` から `notify-tty.sh` を含むエントリを削除し、`~/.claude/sbx-notify/` を削除する。`sbx-claude-hook` のエントリは消さない。
