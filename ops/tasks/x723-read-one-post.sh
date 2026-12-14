#!/bin/bash
# x723（2026-12-14・読むだけ・$0）: 利用者が「意味がわからない」と言った自分の投稿（2132485882188083454）を読む。①待ち行列に同じ投稿番号の行があるか（文面・返信先・どのジョブか）②X の公開データ（syndication）で本文・返信先・日時。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="$RDIR/x723-one-post.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
ID="2132485882188083454"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-600; }
{ echo "# 投稿 $ID を読む（$(date '+%F %T') JST・読むだけ）"; echo
echo "## 待ち行列の該当行"; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);const id=process.argv[2];const m=r.filter(x=>x&&JSON.stringify(x).includes(id));console.log("該当 "+m.length+" 件");m.forEach(x=>{const y=Object.assign({},x);console.log(JSON.stringify(y,null,1).slice(0,2500))})' "$D/post_queue.json" "$ID" 2>&1 | red
echo '```'; echo
echo "## 公開データ（syndication）"; echo '```'
curl -sL -m 25 "https://cdn.syndication.twimg.com/tweet-result?id=$ID&token=a" 2>/dev/null | "$NODE_BIN" -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{const j=JSON.parse(s);console.log(JSON.stringify({text:j.text,created_at:j.created_at,in_reply_to_screen_name:j.in_reply_to_screen_name?"<伏せ>":null,in_reply_to_status_id_str:j.in_reply_to_status_id_str,parent_text:j.parent&&j.parent.text,favorite_count:j.favorite_count,conversation_count:j.conversation_count,quoted:j.quoted_tweet&&j.quoted_tweet.text,photos:(j.photos||[]).length},null,1))}catch(e){console.log("読めない: "+s.slice(0,200))}})' | red
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
