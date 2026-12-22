#!/usr/bin/env bash
# notify-tty.sh を ~/.claude/sbx-notify/ に配置し、
# ~/.claude/settings.json の Stop / Notification にフックを追記する。
# 何度実行しても同じ結果になる。既存のフック(sbx-claude-hook など)は消さない。
#
# 使い方: setup.sh [settings.json のパス]

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
settings="${1:-$claude_dir/settings.json}"
dest_dir="$claude_dir/sbx-notify"
dest="$dest_dir/notify-tty.sh"
matcher="permission_prompt|elicitation_dialog|elicitation_url_dialog|agent_needs_input"

command -v jq >/dev/null 2>&1 || { echo "ERROR: jq が見つからない" >&2; exit 1; }

# 1. スクリプトを配置する
mkdir -p "$dest_dir"
if cmp -s "$script_dir/notify-tty.sh" "$dest" 2>/dev/null; then
  echo "unchanged: $dest"
else
  install -m 0755 "$script_dir/notify-tty.sh" "$dest"
  echo "updated:   $dest"
fi

# 2. settings.json にフックを追記する
if [ ! -e "$settings" ]; then
  echo '{}' >"$settings"
fi
if ! jq empty "$settings" 2>/dev/null; then
  echo "ERROR: $settings が JSON として壊れている。settings.json は変更せずに終了する" >&2
  exit 1
fi

tmp="$(mktemp "${settings}.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

jq --arg dest "$dest" --arg matcher "$matcher" '
  def has_notify: any(.[]?; any(.hooks[]?; (.command // "") | contains("notify-tty.sh")));
  def entry($event): {type: "command", command: ($dest + " " + $event), timeout: 5, async: true};
  .hooks //= {}
  | .hooks.Stop //= []
  | .hooks.Notification //= []
  | if (.hooks.Stop | has_notify) then .
    else .hooks.Stop += [{hooks: [entry("stop")]}] end
  | if (.hooks.Notification | has_notify) then .
    else .hooks.Notification += [{matcher: $matcher, hooks: [entry("notification")]}] end
' "$settings" >"$tmp"

if cmp -s "$tmp" "$settings"; then
  echo "unchanged: $settings"
else
  cat "$tmp" >"$settings"   # 上書き(パーミッションとシンボリックリンクを保つ)
  echo "updated:   $settings"
fi
