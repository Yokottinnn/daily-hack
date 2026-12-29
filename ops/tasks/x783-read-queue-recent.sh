#!/bin/bash
# x783（2026-12-29・読むだけ・$0）: 直近 20 日の予約の投稿が出たか。キューの id・状態・投稿番号を全部読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="$RDIR/x783-read-queue-recent.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 予約キューの状態（$(date '+%F %T') JST・読むだけ・\$0）"; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:q.queue;const since=Date.now()-20*864e5;
r.filter(x=>x&&/^x-(news|analogy|blog|poikatsu|social)-/.test(x.id||"")&&new Date(x.scheduled_at||x.created_at||0).getTime()>since).sort((a,b)=>String(a.scheduled_at).localeCompare(String(b.scheduled_at))).forEach(x=>console.log([x.id,x.status,x.scheduled_at||"-",x.x_tweet_id||"(投稿番号なし)"].join(" | ")))' "$D/post_queue.json" 2>&1
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
