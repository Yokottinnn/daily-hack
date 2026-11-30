#!/bin/bash
# x566（2026-11-30・読むだけ・$0）: 11/30 9:07 に予約した Rocket Now の紹介（作り直し・x563）が出たかを、キューの x_tweet_id と 1 回きりのジョブのログで確かめる。何も押さない。LLM 不使用。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="${OPS_REPORT_DIR:-/tmp}/x566-read-rocketnow-2-posted.md"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(xox[abp]-|sk-ant-|sk-)[A-Za-z0-9_-]{6,}/<伏せ>/g; s/(auth_token=|ct0=)[A-Za-z0-9]+/$1<伏せ>/g'; }
{
echo "# Rocket Now の紹介（作り直し）が出たか（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## キュー"; echo '```'
"$NODE_BIN" -e '
const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);
const e=rows.find(x=>x&&x.id==="x-poikatsu-20261130-rocketnow-invite-2");
if(!e){console.log("entry なし");process.exit(0);}
console.log(JSON.stringify({status:e.status,x_tweet_id:e.x_tweet_id||null,posted_at:e.posted_at||null,last_result:e.last_result||null},null,1));' "$D/post_queue.json" 2>&1
echo '```'
echo; echo "## ジョブのログ（末尾）"; echo '```'
tail -n 25 "$W/logs/publish-rocketnow-invite2-oneshot.log" 2>&1 | cut -c1-300
echo '```'
echo; echo "## ジョブが残っていないか"; echo '```'
launchctl print "gui/$(id -u)/com.dailyhack.publish-rocketnow-invite2-oneshot" >/dev/null 2>&1 && echo "  まだ載っている" || echo "  外れている（走り終えて自分を外した）"
echo '```'
echo; echo "**読むだけ。LLM 不使用（\$0）。**"
} 2>&1 | clean > "$OUT"
head -c 400 "$OUT"
exit 0
