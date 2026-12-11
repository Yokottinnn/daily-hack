#!/bin/bash
# x643（2026-12-11・読むだけ・$0）: 12/10 有明・12/11 地下鉄の予約が出ていない（キュー: awaiting_approval・last NG thread-main-exec）。原因を実物で読む。① 2 本のログの末尾 ② 予約ジョブ（launchd）の状態 ③ キューの該当 2 件の last_result ④ Chrome(CDP)の状態。何も押さない・LLM 不使用。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="$RDIR/x643-read-missed-publish-logs.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 出なかった予約の原因（$(date '+%F %T') JST・読むだけ・\$0）"; echo
for n in ariake-xmas-ws subway-ranking; do
  echo "## ログ: $n"; echo '```'
  ls -la "$W"/logs/publish-"$n"-oneshot*.log 2>&1 | head -5
  for f in "$W"/logs/publish-"$n"-oneshot.log "$W"/logs/publish-"$n"-oneshot-out.log "$W"/logs/publish-"$n"-oneshot-err.log; do [ -f "$f" ] && { echo "--- $f"; tail -c 2500 "$f"; }; done
  echo '```'; echo
done
echo "## launchd"; echo '```'
for n in ariake-xmas-ws subway-ranking jleague conbini; do launchctl print "gui/$(id -u)/com.dailyhack.publish-$n-oneshot" 2>&1 | grep -E "state|runs|last exit|path" | head -4; ls "$HOME/Library/LaunchAgents" 2>/dev/null | grep -i "publish-.*$n" ; done
echo '```'; echo
echo "## キュー"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const q=JSON.parse(fs.readFileSync(process.argv[1]+"/post_queue.json","utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);
for(const e of rows){if(!e||!/^x-(news-20261210-ariake|blog-20261211-subway)/.test(String(e.id)))continue;console.log(e.id,e.status,"auto_publish="+e.auto_publish,JSON.stringify(e.last_result||{}).slice(0,600));}' "$D" 2>&1
echo '```'; echo
echo "## CDP"; echo '```'; curl -sS --max-time 5 http://127.0.0.1:18810/json/version 2>&1 | head -c 200; echo; echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
