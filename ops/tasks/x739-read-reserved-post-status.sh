#!/bin/bash
# x739（2026-12-20・読むだけ・$0）: 予約した投稿（x-*）が出たか。キューの状態と投稿番号（出た証拠）と、予約のジョブが載っているかを読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="$RDIR/x739-read-reserved-post-status.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 予約した投稿の状態（$(date '+%F %T') JST・読むだけ・\$0）"; echo; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);const m=r.filter(x=>x&&/^x-(news|analogy|blog|poikatsu|social)-/.test(x.id||"")&&String(x.created_at||"")>="2026-12-10");console.log("対象 "+m.length+" 件");m.forEach(x=>console.log(x.id,x.status,"tweet_id="+(x.x_tweet_id||x.tweet_id||"なし"),"scheduled="+(x.scheduled_at||"-"),"posted_at="+(x.posted_at||"-"),"err="+String(x.last_error||x.error||"").slice(0,80)))' "$D/post_queue.json" 2>&1 | cut -c1-230
echo '```'; echo; echo "## 予約のジョブ（載っているもの）"; echo '```'
launchctl list 2>/dev/null | grep -a "publish-.*-oneshot" | cut -c1-120
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
