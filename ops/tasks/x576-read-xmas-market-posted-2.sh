#!/bin/bash
# x576（2026-12-05・読むだけ・$0）: クリスマスマーケット 8 会場（x-blog-20261204-xmas-market-hikaku）が出たかを、キューの x_tweet_id と x575 のレポート・ログで確かめる。何も押さない。LLM 不使用。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="${OPS_REPORT_DIR:-/tmp}/x576-read-xmas-market-posted-2.md"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(xox[abp]-|sk-ant-|sk-)[A-Za-z0-9_-]{6,}/<伏せ>/g; s/(auth_token=|ct0=)[A-Za-z0-9]+/$1<伏せ>/g'; }
{
echo "# クリスマスマーケット 8 会場が出たか（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## キュー"; echo '```'
"$NODE_BIN" -e '
const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);
const e=rows.find(x=>x&&x.id==="x-blog-20261204-xmas-market-hikaku");
if(!e){console.log("entry なし");process.exit(0);}
console.log(JSON.stringify({status:e.status,x_tweet_id:e.x_tweet_id||null,t2:(e.thread_chain&&e.thread_chain[1]&&e.thread_chain[1].x_tweet_id)||null,posted_at:e.posted_at||null,last_result:e.last_result||null},null,1));' "$D/post_queue.json" 2>&1
echo '```'
echo; echo "## ジョブのログ（末尾）"; echo '```'
tail -n 25 "$W/logs/publish-xmas-market-hikaku2-oneshot.log" 2>&1 | cut -c1-300
echo '```'
echo; echo "## ジョブが残っていないか"; echo '```'
launchctl print "gui/$(id -u)/com.dailyhack.publish-xmas-market-hikaku2-oneshot" >/dev/null 2>&1 && echo "  まだ載っている" || echo "  外れている（走り終えて自分を外した）"
echo '```'
echo; echo "**読むだけ。LLM 不使用（\$0）。**"
} 2>&1 | clean > "$OUT"
head -c 400 "$OUT"
exit 0
