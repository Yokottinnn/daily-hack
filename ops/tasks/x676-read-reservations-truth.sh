#!/bin/bash
# x676（2026-12-12・読むだけ・$0）: 12/13 に予約が 3 つ見える、という利用者の指摘の裏取り。Mac の ① 予約ジョブ（launchd の publish-*-oneshot）の日時 ② キューの予約（awaiting_approval で scheduled_at が 12/12 以降）の id・状態・日時 を読む。何も変えない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; LA="$HOME/Library/LaunchAgents"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="$RDIR/x676-read-reservations-truth.md"; mkdir -p "$RDIR"
{ echo "# 予約の実物（$(date '+%F %T') JST・読むだけ）"; echo; echo "## ① 予約ジョブ（plist の日時）"; echo '```'
for P in "$LA"/com.dailyhack.publish-*-oneshot.plist; do [ -f "$P" ] || continue
  LAB="$(basename "$P" .plist)"
  T="$(plutil -extract StartCalendarInterval json -o - "$P" 2>/dev/null)"
  L="$(launchctl print "gui/$(id -u)/$LAB" >/dev/null 2>&1 && echo 載っている || echo 載っていない)"
  echo "$LAB | $T | $L"
done
echo '```'; echo; echo "## ② キューの予約（scheduled_at が 12/12 以降）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const q=JSON.parse(fs.readFileSync(process.argv[1]+"/post_queue.json","utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);
const jst=t=>new Date(new Date(t).getTime()+9*3600e3).toISOString().slice(5,16).replace("T"," ");
rows.filter(e=>e&&e.scheduled_at&&e.scheduled_at>="2026-12-11"&&!/^comment-/.test(e.id)).sort((a,b)=>String(a.scheduled_at).localeCompare(String(b.scheduled_at))).forEach(e=>console.log(jst(e.scheduled_at)+" JST | "+e.id+" | "+e.status+" | auto="+e.auto_publish+" | "+(e.x_tweet_id?"出た":"未")));' "$D" 2>&1
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
