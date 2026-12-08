#!/bin/bash
# x638（2026-12-08）: おせち2027（x597・12/8 11:52 の予約・2 投稿スレッド）の 2 通目（記事の URL）が出ているかを読む。読むだけ・費用 $0・LLM 不使用。
# 利用者「これスレッドへの2通目の投稿ってないんだっけ？おせちの詳細のリンクは？」（投稿 URL の ID 2130134589721247936）
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; L="$W/logs"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x638-read-osechi-thread.md"
{
echo "# おせち2027のスレッド（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. キューの中身（id: x-blog-20261208-osechi-2027）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const q=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);
const e=rows.find(x=>x&&x.id==="x-blog-20261208-osechi-2027");
if(!e){console.log("見つからない");process.exit(0)}
const o={id:e.id,status:e.status,kind:e.kind,x_tweet_id:e.x_tweet_id,posted_at:e.posted_at,last_result:e.last_result,
 chain:(e.thread_chain||[]).map(c=>({role:c.role,x_tweet_id:c.x_tweet_id||null,text_head:String(c.text||"").slice(0,60),text_len:String(c.text||"").length,has_url:/daily-hack\.fieldbeside\.com/.test(String(c.text||"")),images:String(c.image_path||"").split(",").filter(Boolean).length}))};
console.log(JSON.stringify(o,null,1));' "$D/post_queue.json" 2>&1
echo '```'
echo; echo "## 2. 実行ログ（publish-osechi-2027-oneshot.log）の末尾 40 行"; echo '```'
tail -40 "$L/publish-osechi-2027-oneshot.log" 2>/dev/null | cut -c1-260 | sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g'
echo '```'
echo; echo "## 3. run-publish.sh のスレッドの出し方（2 通目のところ）"; echo '```'
grep -n -E 'thread|reply|chain|2/2|role' "$W/scripts/run-publish.sh" 2>/dev/null | head -20 | cut -c1-200
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
