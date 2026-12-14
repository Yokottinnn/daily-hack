#!/bin/bash
# x716（2026-12-14・読むだけ・$0）: 朝 7 時以降のフォロー解除の結果と、待ち行列に入れた返信が X に出たか（投稿番号）を読む。元は x703。: 検索を話題の欄に変えたあとの返信ジョブ（comment-warmup）のログと、今日の返信の実数を読む。何も押さない。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"; OUT="$RDIR/x716-unfollow-and-replies.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-210; }
{ echo "# 返信ジョブの結果（$(date '+%F %T') JST・読むだけ）"; echo; echo "## comment-orchestrator（直近）"; echo '```'; tail -30 "$L/comment-orchestrator.log" 2>/dev/null | red; echo '```'; echo
echo "## follow-balance（直近・解除の件数）"; echo '```'; tail -25 "$L/follow-balance.log" 2>/dev/null | red; echo '```'; echo
echo "## mutual-prune（直近）"; echo '```'; tail -12 "$L/mutual-prune.log" 2>/dev/null | red; echo '```'; echo
echo "## 今日の返信（キューの comment-*・投稿番号つき）"; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);const today=new Date(Date.now()+9*3600e3).toISOString().slice(0,10);const x=r.filter(e=>e&&/^comment-/.test(String(e.id))&&String(e.posted_at||e.created_at||"").slice(0,10)>=today.slice(0,10)||false);console.log("今日（JST 日付 "+today+" の UTC 日付以降）の comment 行 "+x.length+" 件");x.slice(-8).forEach(e=>console.log(" - "+e.id+" "+e.status+" "+(e.x_tweet_id||"-")));' "$W/data/post_queue.json" 2>&1 | red
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
