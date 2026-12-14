#!/bin/bash
# x717（2026-12-14・読むだけ・$0）: ①返信の待ち行列（comment-20261213-*・comment-20261214-*）の状態と投稿番号（出た証拠）②12/14 の follow-balance のログ ③mutual-prune が「自分のハンドルが読めない」と止まる箇所のソース を読む。何も押さない。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"; D="$W/data"; OUT="$RDIR/x717-reply-queue-and-handle.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-210; }
{ echo "# 返信の待ち行列と解除（$(date '+%F %T') JST・読むだけ）"; echo
echo "## 返信の待ち行列（comment-20261213・comment-20261214）"; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);const m=r.filter(x=>x&&/^comment-2026121[34]/.test(x.id||""));console.log("対象 "+m.length+" 件");const c={};m.forEach(x=>{const k=(x.status||"?")+(x.x_tweet_id||x.tweet_id?" +投稿番号あり":"");c[k]=(c[k]||0)+1});console.log(JSON.stringify(c));m.slice(-12).forEach(x=>console.log(x.id,x.status,"tweet_id="+(x.x_tweet_id||x.tweet_id||"なし"),"scheduled="+(x.scheduled_at||"-"),"auto="+x.auto_publish,"posted_at="+(x.posted_at||"-"),"err="+String(x.last_error||x.error||"").slice(0,80)))' "$D/post_queue.json" 2>&1 | red
echo '```'; echo
echo "## follow-balance（12/14 の行）"; echo '```'; grep -a "2026-12-14" "$L/follow-balance.log" 2>/dev/null | tail -25 | red; echo '```'; echo
echo "## mutual-prune のハンドル読み取り（ソース）"; echo '```'
P="$W/scripts/mutual-prune.js"; grep -n "ハンドルが読めない" "$P" | head -3
N="$(grep -n "ハンドルが読めない" "$P" | head -1 | cut -d: -f1)"; [ -n "$N" ] && sed -n "$((N>40?N-40:1)),$((N+2))p" "$P" | cut -c1-200
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
