#!/bin/bash
# x725（2026-12-14・$0）: 意味の通らない自動返信が出たので、原因が分かるまで自動返信のジョブを止める（利用者がダイアログで「原因が分かるまで自動返信を止める」を選んだ）。止めるのは返信を出すジョブだけ（comment-warmup・incoming-reply-watcher・quick-reply-watcher があれば）。plist を .disabled にリネームして外す（一覧から消さない。決まりどおり）。直したら元に戻す。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x725-pause-auto-reply.md"; LA="$HOME/Library/LaunchAgents"; U="$(id -u)"
{ echo "# 自動返信を止める（$(date '+%F %T') JST）"; echo '```'
for L in ai.openclaw.comment-warmup ai.openclaw.incoming-reply-watcher ai.openclaw.quick-reply-watcher; do
  P="$LA/$L.plist"
  if [ -f "$P" ]; then
    launchctl bootout "gui/$U/$L" 2>/dev/null; mv "$P" "$P.disabled"
    if launchctl print "gui/$U/$L" >/dev/null 2>&1; then echo "$L: **まだ載っている**"; else echo "$L: 外した（plist は .disabled）"; fi
  elif [ -f "$P.disabled" ]; then echo "$L: もう止めてある"; else echo "$L: plist が無い"; fi
done
echo '```'; echo; echo "戻すとき: mv \"\$LA/<ラベル>.plist.disabled\" \"\$LA/<ラベル>.plist\" して launchctl bootstrap gui/\$(id -u) <plist>"
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
