#!/bin/bash
# x757（2026-12-22）: キューへの書き戻しが、別の書き込みに上書きされて消えた 2 件（12/22 来日アーティスト・12/21 Wish Neon Park）を、Mac のログに残った投稿番号どおりに「投稿済み」へ直す。直す前に現在の行を表示し、書くのは該当 2 行だけ。投稿はしない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="$RDIR/x757-repair-queue-writeback.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# キューの書き戻しの修復（$(date '+%F %T') JST）"; echo '```'
cp "$D/post_queue.json" "$D/post_queue.json.bak-x757"
"$NODE_BIN" -e '
const fs=require("fs");const qp=process.argv[1];const q=JSON.parse(fs.readFileSync(qp,"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);
const fix=[["x-news-20261222-artists-2027","2135212289485840678","2135212418448167029","2026-12-22T03:14:53.000Z"],["x-news-20261221-wish-neon-park","2134845713133736110","2134845788027326655","2026-12-21T02:57:56.000Z"]];
for(const [id,t1,t2,at] of fix){const e=rows.find(x=>x&&x.id===id);if(!e){console.log(id+" 行なし");continue;}
 console.log(id+" 直す前: status="+e.status+" tweet="+(e.x_tweet_id||"なし"));
 if(e.status==="posted"&&e.x_tweet_id){console.log("  もう投稿済み。触らない");continue;}
 e.status="posted";e.x_tweet_id=t1;e.posted_at=at;e.auto_publish=false;
 if(e.thread_chain&&e.thread_chain[0])e.thread_chain[0].x_tweet_id=t1;if(e.thread_chain&&e.thread_chain[1])e.thread_chain[1].x_tweet_id=t2;
 e._repaired_by="x757（ログの投稿番号どおり）";console.log("  → posted / "+t1);}
fs.writeFileSync(qp+".tmp",JSON.stringify(q,null,2));fs.renameSync(qp+".tmp",qp);' "$D/post_queue.json" 2>&1
echo '```'; echo; echo "## 直したあとの確認"; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:q.queue;r.filter(x=>x&&/20261222-artists|20261221-wish/.test(x.id||"")).forEach(x=>console.log(x.id,x.status,"tweet_id="+(x.x_tweet_id||"なし")))' "$D/post_queue.json" 2>&1
echo '```'; } > "$OUT" 2>&1
head -c 400 "$OUT"; exit 0
