#!/bin/bash
# x690（2026-12-13・読むだけ・$0）: コンビニの都道府県別店舗数の予約が二重になっていないかを Mac の実物で読む。launchd の予約ジョブ（oneshot 全部）と、投稿キューのコンビニ関連の行（id・status・予定・x_tweet_id）。何も変えない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x690-conbini-reservations.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# コンビニ予約の二重チェック（$(date '+%F %T') JST・読むだけ）"; echo
echo "## launchd の予約ジョブ（com.dailyhack.publish-*-oneshot）"; echo '```'
for P in "$HOME"/Library/LaunchAgents/com.dailyhack.publish-*-oneshot.plist; do [ -f "$P" ] || continue
  L="$(basename "$P" .plist)"; S="$(plutil -extract StartCalendarInterval xml1 -o - "$P" 2>/dev/null | tr -d '\n\t ' | sed -E 's/<[^>]*key>/ /g; s/<\/?(dict|integer|array)>/ /g' | cut -c1-80)"
  ST="$(launchctl print "gui/$(id -u)/$L" 2>/dev/null | grep -a -m1 'state =' | tr -s ' ')"
  echo "$L | $S |$ST"; done; echo '```'; echo
echo "## 投稿キューのコンビニ関連"; echo '```'
"$NODE_BIN" -e '
const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);
r.filter(x=>x&&/conbini/i.test(JSON.stringify([x.id,x.set_key]))).forEach(x=>console.log([x.id,x.status,x.auto_publish,x.scheduled_at||x.scheduled||"",x.x_tweet_id||x.tweet_id||"-",x._superseded_by||""].join(" | ")));
console.log("該当 "+r.filter(x=>x&&/conbini/i.test(JSON.stringify([x.id,x.set_key]))).length+" 件");' "$W/data/post_queue.json" 2>&1
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
