#!/bin/bash
# x760（2026-12-24・読むだけ・$0）: 20:43 のごみの予約（x-news-20261224-chuo-gomi）が出たか。キューの状態・投稿番号と、ジョブのログ末尾を読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="$RDIR/x760-read-gomi-post.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# ごみの予約の状態（$(date '+%F %T') JST・読むだけ・\$0）"; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:q.queue;r.filter(x=>x&&/chuo-gomi|20261222-(artists|live)/.test(x.id||"")).forEach(x=>console.log(x.id,x.status,"tweet_id="+(x.x_tweet_id||x.tweet_id||"なし"),"scheduled="+(x.scheduled_at||"-"),"posted_at="+(x.posted_at||"-")))' "$D/post_queue.json" 2>&1 | cut -c1-200
echo '```'; echo; echo "## ログ末尾"; echo '```'; tail -10 "$W/logs/publish-chuo-gomi-oneshot.log" 2>&1 | cut -c1-200; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
