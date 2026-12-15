#!/bin/bash
# x734（2026-12-16・読むだけ・$0）: 朝の確認。①incoming-reply-watcher（x732/x733 で直して再開）の 12/15 22:50 JST 以降のログ・自動返信の文面（広告・営業に言い返す文が無いか）・フォローの呼び出しが走っていないか ②コメント返信（comment-20261215・comment-20261216）の状態と投稿番号 ③mutual-prune（x722 のあと）④follow-balance の 12/15〜12/16 の外した件数。他人のハンドルは伏せる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"; D="$W/data"; OUT="$RDIR/x734-morning-check.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-260; }
{ echo "# 朝の確認（$(date '+%F %T') JST・読むだけ）"; echo
echo "## ① incoming-reply-watcher（12/15 13:50 UTC 以降）"; echo '```'
grep -a "2026-12-1[56]T" "$L/incoming-reply-watcher.log" 2>/dev/null | awk '$1 >= "[2026-12-15T13:50"' | tail -40 | red
echo '--- 自動返信の文面（状態ファイルの末尾 5 件）'
"$NODE_BIN" -e 'const s=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));(s.auto_replies||[]).slice(-5).forEach(a=>console.log(a.posted_at,a.pattern,JSON.stringify(a.auto_reply_text)))' "$D/incoming-reply-state.json" 2>&1 | red
echo '```'; echo
echo "## ② コメント返信（comment-20261215・comment-20261216）"; echo '```'
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);const m=r.filter(x=>x&&/^comment-2026121[56]/.test(x.id||""));const c={};m.forEach(x=>{const k=(x.status||"?")+(x.x_tweet_id||x.tweet_id?"+番号":"");c[k]=(c[k]||0)+1});console.log("対象 "+m.length+" 件 "+JSON.stringify(c));m.slice(-6).forEach(x=>console.log(x.id,x.status,x.x_tweet_id||x.tweet_id||"なし",x.posted_at||"-"))' "$D/post_queue.json" 2>&1 | red
echo '```'; echo
echo "## ③ mutual-prune（直近）"; echo '```'; tail -14 "$L/mutual-prune.log" 2>/dev/null | red; echo '```'; echo
echo "## ④ follow-balance（12/15〜12/16 の行のうち外した件数の行）"; echo '```'; grep -a "2026-12-1[56]T" "$L/follow-balance.log" 2>/dev/null | grep -a "=== 外した" | tail -6 | red; echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
