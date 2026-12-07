#!/usr/bin/env bash
# Claude Code のフックから呼ばれ、端末に通知を出す。
#   1. OSC 777 (notify) を tmux passthrough で包んで出す → ghostty が macOS 通知を出す
#   2. ベル (BEL) を出す → tmux の alert-bell が発火し、ペインの色が変わる
#
# 使い方: notify-tty.sh <stop|notification|test>   (stdin にフックの JSON)
#
# 環境変数:
#   SBX_NOTIFY_TITLE        通知のタイトル(既定: Claude Code)
#   SBX_NOTIFY_PASSTHROUGH  0 にすると tmux passthrough で包まない
#   SBX_NOTIFY_TTY          書き込み先の端末を明示する(テスト用)

set -u

event="${1:-stop}"
input="$(cat 2>/dev/null || true)"

project="$(basename "${CLAUDE_PROJECT_DIR:-$PWD}")"
title="${SBX_NOTIFY_TITLE:-Claude Code}"

json_field() {
  command -v jq >/dev/null 2>&1 || return 0
  printf '%s' "$input" | jq -r "$1 // empty" 2>/dev/null || true
}

# Stop は「作業が本当に終わったとき」だけ通知する。次の場合は途中の一時停止なので黙る:
#   - stop_hook_active が true(別の Stop フックが止めて、Claude が作業を続ける)
#   - background_tasks が空でない(バックグラウンドの作業が終わると Claude がまた動き出す)
#   - session_crons が空でない(/loop や ScheduleWakeup で Claude がまた動き出す)
# 古い Claude Code にはこれらのフィールドがない。ないときは通知する。
if [ "$event" = "stop" ]; then
  pending="$(json_field '
    if .stop_hook_active == true then "stop_hook_active"
    elif ((.background_tasks // []) | length) > 0 then "background_tasks"
    elif ((.session_crons // []) | length) > 0 then "session_crons"
    else null end')"
  [ -n "$pending" ] && exit 0
fi

case "$event" in
  stop) body="完了: ${project}" ;;
  notification)
    msg="$(json_field '.message')"
    body="${msg:-入力待ち}: ${project}"
    ;;
  test) body="テスト通知: ${project}" ;;
  *) body="${event}: ${project}" ;;
esac

# OSC 777 は ';' を区切りに使うので、本文の ';' と制御文字を取り除く
sanitize() { printf '%s' "$1" | tr -d '\000-\037\177' | tr ';' ','; }
title="$(sanitize "$title")"
body="$(sanitize "$body")"

# 書き込み先の端末を探す。
# フックには制御端末がないことが多い(/dev/tty が開けない)ので、
# 親プロセスをたどって /dev/pts/* を握っているプロセス(claude 本体)を探す。
find_tty() {
  if [ -n "${SBX_NOTIFY_TTY:-}" ]; then
    printf '%s' "$SBX_NOTIFY_TTY"
    return 0
  fi
  if (: >/dev/tty) 2>/dev/null; then
    printf '/dev/tty'
    return 0
  fi
  local pid=$$ fd target
  while [ -n "$pid" ] && [ "$pid" -gt 1 ] 2>/dev/null; do
    for fd in 0 1 2; do
      target="$(readlink "/proc/$pid/fd/$fd" 2>/dev/null || true)"
      case "$target" in
        /dev/pts/[0-9]*)
          if [ -w "$target" ]; then
            printf '%s' "$target"
            return 0
          fi
          ;;
      esac
    done
    pid="$(awk '/^PPid:/ {print $2}' "/proc/$pid/status" 2>/dev/null || true)"
  done
  return 1
}

tty_path="$(find_tty)" || exit 0

esc=$'\033'
bel=$'\a'
osc="${esc}]777;notify;${title};${body}${bel}"
if [ "${SBX_NOTIFY_PASSTHROUGH:-1}" != "0" ]; then
  # tmux passthrough: ESC P tmux; <中の ESC は二重にする> ESC \
  osc="${esc}Ptmux;${osc//${esc}/${esc}${esc}}${esc}\\"
fi

printf '%s%s' "$osc" "$bel" >"$tty_path" 2>/dev/null || true
exit 0
