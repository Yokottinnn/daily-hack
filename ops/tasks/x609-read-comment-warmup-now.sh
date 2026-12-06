#!/bin/bash
# x609（2026-12-06）: x608 で起動した返信（comment-warmup）が動いたかを読む。読むだけ・$0・LLM 不使用。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"; LA="$HOME/Library/LaunchAgents"; UIDN="$(id -u)"
OUT="${OPS_REPORT_DIR:-/tmp}/x609-read-comment-warmup-now.md"
hide() { sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | cut -c1-230; }
{
echo "# 返信が動いたか（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## ログの末尾 30 行（最終更新 $(stat -f '%Sm' -t '%m-%d %H:%M' "$L/comment-warmup.log" 2>/dev/null)）"; echo '```'; tail -30 "$L/comment-warmup.log" 2>/dev/null | hide; echo '```'
echo; echo "## launchd"; echo '```'; launchctl print "gui/$UIDN/ai.openclaw.comment-warmup" 2>&1 | grep -E 'state =|runs =|last exit code|arguments|jitter|/bin/' | head -10; echo '```'
echo; echo "## 動いているプロセス"; echo '```'; ps -axo pid,etime,command | grep -E 'comment-(warmup|orchestrator)|x-jitter' | grep -v grep | cut -c1-200 | head -6; echo '```'
echo; echo "## キューに積まれた返信の下書き（直近 5 件・状態だけ）"; echo '```'
"$(command -v node || echo /usr/local/bin/node)" -e 'const fs=require("fs");try{const q=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));const r=(Array.isArray(q)?q:(q.queue||q.items||q.posts||[])).filter(x=>x&&/comment|reply/i.test(String(x.kind||x.id))).slice(-5);r.forEach(x=>console.log((x.created_at||"")+" "+(x.status||"")+" "+String(x.id).slice(0,40)))}catch(e){console.log("読めない: "+e.message)}' "$W/data/post_queue.json" 2>&1
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
