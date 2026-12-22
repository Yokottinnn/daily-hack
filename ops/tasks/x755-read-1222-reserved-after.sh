#!/bin/bash
# x755（2026-12-22・読むだけ・$0）: 12/22 の予約（来日アーティスト 12:11・ライブ 20:08）が出たか。キューの状態と投稿番号、予約ジョブのログ末尾を読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="$RDIR/x755-read-1222-reserved.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 12/22 の予約の状態（$(date '+%F %T') JST・読むだけ・\$0）"; echo; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||[]);const m=r.filter(x=>x&&/^x-(news|blog)-2026122[23]-/.test(x.id||""));console.log("対象 "+m.length+" 件");m.forEach(x=>console.log(x.id,x.status,"tweet_id="+(x.x_tweet_id||x.tweet_id||"なし"),"scheduled="+(x.scheduled_at||"-"),"posted_at="+(x.posted_at||"-")))' "$D/post_queue.json" 2>&1 | cut -c1-200
echo '```'; for n in artists-2027 live-2027; do echo; echo "## $n のログ末尾"; echo '```'; tail -6 "$W/logs/publish-$n-r2-oneshot.log" 2>&1 | cut -c1-200; echo '```'; done; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
