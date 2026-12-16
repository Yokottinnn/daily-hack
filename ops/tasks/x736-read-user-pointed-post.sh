#!/bin/bash
# x736（2026-12-16・読むだけ・$0）: 利用者が「いい感じの返信をして」と指した他人の投稿（2132951333271416833）の本文・日時・返信先・画像の有無・いいね数を読む（返信の文面は読んでから書く）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x736-pointed-post.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
ID="2132951333271416833"
{ echo "# 投稿 $ID を読む（$(date '+%F %T') JST・読むだけ）"; echo '```'
curl -sL -m 25 "https://cdn.syndication.twimg.com/tweet-result?id=$ID&token=a" 2>/dev/null | "$NODE_BIN" -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{const j=JSON.parse(s);console.log(JSON.stringify({user:j.user&&j.user.screen_name,name:j.user&&j.user.name,followers:null,text:j.text,created_at:j.created_at,lang:j.lang,favorite_count:j.favorite_count,conversation_count:j.conversation_count,reply_to:j.in_reply_to_screen_name,parent_text:j.parent&&j.parent.text,quoted:j.quoted_tweet&&j.quoted_tweet.text,photos:(j.photos||[]).map(p=>p.accessibilityLabel||"画像"),video:!!j.video,isEdited:j.isEdited},null,1))}catch(e){console.log("読めない: "+s.slice(0,300))}})'
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
