#!/bin/bash
# **Rocket Now の紹介の投稿を、いますぐ出す（x562）。x561 で 11/30 12:08 に積んだジョブを、時刻を待たずに今走らせる。費用 $0。**
# 利用者（2026-11-29 21:1x JST ダイアログの回答）:「時刻を変える, いますぐ投稿して」。
POST_APPROVAL_QUOTE="いますぐ投稿して"
POST_APPROVAL_AT="2026-11-29 21:1x JST（ダイアログの回答）"
POST_SET_KEY="poikatsu-rocketnow-invite"
# 走らせるのは x561 が置いた 1 回きりのジョブ（中で投稿の経路を呼び、結果をキューに書き戻し、自分を外す）。二重に出さないため、キューに x_tweet_id が既にあれば何もしない。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; UIDN="$(id -u)"; LABEL="com.dailyhack.publish-rocketnow-invite-oneshot"; ID="x-poikatsu-20261130-rocketnow-invite"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x562-post-rocketnow-now.md"; LOG="$W/logs/publish-rocketnow-invite-oneshot.log"
qstate() { "$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);const e=r.find(x=>x&&x.id===process.argv[2]);console.log(e?("status="+e.status+" x_tweet_id="+(e.x_tweet_id||"なし")+" last="+JSON.stringify(e.last_result||null).slice(0,200)):"キューに無い")' "$D/post_queue.json" "$ID"; }
{
echo "# Rocket Now の紹介をいますぐ出す（$(date '+%Y-%m-%d %H:%M:%S') JST・\$0）"
echo '```'; echo "前: $(qstate)"
if qstate | grep -q 'x_tweet_id=[0-9]'; then echo "もう出ている。何もしない"; echo '```'; exit 0; fi
launchctl print "gui/$UIDN/$LABEL" >/dev/null 2>&1 || { echo "**ジョブが載っていない。止まる**"; echo '```'; exit 1; }
launchctl kickstart "gui/$UIDN/$LABEL"; echo "kickstart rc=$?"
for i in $(seq 1 24); do sleep 5; qstate | grep -q 'x_tweet_id=[0-9]' && break; done
echo "後: $(qstate)"
echo '```'
echo; echo "## ログ（末尾 25 行）"; echo '```'
tail -25 "$LOG" 2>/dev/null | perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(playwright\.js) \\?"[A-Za-z0-9+\/=]{20,}\\?"/$1 <本文>/g' | cut -c1-260
echo '```'
} > "$OUT" 2>&1
grep -E '後:' "$OUT" | head -1
exit 0
