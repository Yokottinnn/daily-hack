#!/bin/bash
# x790（2026-12-30・費用 $0）: ららぽーと豊洲の元日営業の予約（12/30 12:06・x786）を取り消す。利用者「予約を取り消して、コメントの直しを入れてから出す」。ジョブを外し、キューの行を superseded にする。投稿はしない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; S="$W/scripts"; LA="$HOME/Library/LaunchAgents"
LABEL="com.dailyhack.publish-lalaport-newyear-oneshot"; UID_N="$(id -u)"; ID="x-news-20261230-lalaport-newyear"
OUT="$RDIR/x790-cancel-lalaport-newyear.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# ららぽーとの予約を取り消す（$(date '+%F %T') JST）"; echo '```'
launchctl bootout "gui/$UID_N/$LABEL" 2>&1 | head -2; echo "bootout rc=${PIPESTATUS[0]}"
rm -f "$LA/$LABEL.plist" "$S/publish-lalaport-newyear-oneshot.sh"; ls "$LA" | grep -c lalaport-newyear | sed 's/^/plist 残り: /'
"$NODE_BIN" -e 'const fs=require("fs");const [qp,id]=process.argv.slice(1);const q=JSON.parse(fs.readFileSync(qp,"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts);
const e=r.find(x=>x&&x.id===id);if(!e){console.log("キューに行なし");process.exit(0);}
console.log("取り消し前:",e.status,e.x_tweet_id||"(投稿番号なし)");
if(e.status==="posted"){console.log("すでに投稿済み。変更しない");process.exit(0);}
e.status="superseded";e.auto_publish=false;e._superseded_by="取り消し（利用者 12/30）";
fs.writeFileSync(qp+".tmp",JSON.stringify(q,null,2));fs.renameSync(qp+".tmp",qp);JSON.parse(fs.readFileSync(qp,"utf8"));console.log("取り消し後:",e.status);' "$D/post_queue.json" "$ID" 2>&1
echo '--- 載っているか（無ければ消えた） ---'
if launchctl print "gui/$UID_N/$LABEL" >/dev/null 2>&1; then echo "まだ載っている"; else echo "載っていない（取り消し済み）"; fi
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
