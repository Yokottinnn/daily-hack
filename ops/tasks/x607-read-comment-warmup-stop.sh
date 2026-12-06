#!/bin/bash
# x607（2026-12-06）: 返信（comment-warmup・comment-orchestrator）が 11/18 から出ていない理由を読む。読むだけ・$0・LLM 不使用。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"; LA="$HOME/Library/LaunchAgents"; UIDN="$(id -u)"; PB=/usr/libexec/PlistBuddy
OUT="${OPS_REPORT_DIR:-/tmp}/x607-read-comment-warmup-stop.md"
hide() { sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | cut -c1-230; }
{
echo "# 返信が止まっている理由（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
for J in comment-warmup comment-orchestrator incoming-reply-watcher; do
  echo; echo "## $J"; echo '### launchd'; echo '```'
  P="$LA/ai.openclaw.$J.plist"; [ -f "$P" ] || P="$(ls "$LA"/*"$J"* 2>/dev/null | head -1)"
  if [ -n "$P" ] && [ -f "$P" ]; then echo "${P#$HOME/}"; LBL="$("$PB" -c 'Print :Label' "$P" 2>/dev/null)"
    launchctl print "gui/$UIDN/$LBL" 2>&1 | grep -E 'state =|runs =|last exit code' | head -4
    "$PB" -c 'Print :StartCalendarInterval' "$P" 2>&1 | tr -s ' \n' ' ' | cut -c1-300; echo
    "$PB" -c 'Print :EnvironmentVariables' "$P" 2>&1 | grep -vE 'PATH|HOME|TOKEN|KEY|SECRET' | head -14
  else echo "plist が無い／無効"; ls "$LA" | grep -iE "$J" | head -3; fi
  echo '```'; echo '### ログの末尾（日付つきの行・最後の 14 行）'; echo '```'
  for f in "$L/$J.log" "$L/$J-err.log" "$L/$J.stderr.log"; do [ -f "$f" ] && { echo "-- ${f#$HOME/}（最終更新 $(stat -f '%Sm' -t '%m-%d %H:%M' "$f")）"; grep -E '^\[?20[0-9]{2}-' "$f" | tail -14 | hide; }; done
  echo '```'
done
echo; echo "## 返信の台帳（x-action-ledger の reply・日ごと）と、最後の返信"; echo '```'
"$(command -v node || echo /usr/local/bin/node)" -e '
const fs=require("fs");try{const j=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));const rows=(j.reply||[]);const by={};for(const t of rows){const d=new Date(new Date(t).getTime()+9*3600e3).toISOString().slice(0,10);by[d]=(by[d]||0)+1}
console.log("台帳の reply:", Object.keys(by).sort().map(d=>d+" "+by[d]).join(" / ")||"なし");}catch(e){console.log("読めない: "+e.message)}' "$W/data/x-action-ledger.json" 2>&1
echo '```'
echo; echo "## 返信を止める条件（comment-warmup.js の関所・止める・skip の行）"; echo '```'
S="$W/scripts/comment-warmup.js"; [ -f "$S" ] && grep -nE 'SKIP|skip|halt|stop|return;|process\.exit|REPLY_|MAX_PICKS|tone|gate|shadow|suspend|disabled' "$S" | cut -c1-200 | head -40
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
