#!/bin/bash
# x602（2026-12-06）: 自分から探してフォローする経路（competitor-follower-follow / hashtag-follow / x-follower-follow / follow-daily / follow-morning）が、ここ 1 週間ほぼ動いていない理由を読む。読むだけ・費用 $0・LLM 不使用。
# 見るもの: ① launchd の状態（載っているか・最後の終了コード・実行回数）② 起動時刻と環境変数 ③ ログの末尾 ④ スクリプトの「止める条件」（比率・上限・時刻・連続失敗）の行。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"; LA="$HOME/Library/LaunchAgents"; UIDN="$(id -u)"
OUT="${OPS_REPORT_DIR:-/tmp}/x602-read-follow-routes-stalled.md"
hide() { sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g; s#(x\.com|twitter\.com)/[A-Za-z0-9_]+#\1/<伏せ>#g' | cut -c1-230; }
{
echo "# 自分から探してフォローする経路が止まっている理由（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
for J in competitor-follower-follow hashtag-follow x-follower-follow follow-daily follow-morning; do
  echo; echo "## $J"
  LB="ai.openclaw.$J"; P="$LA/$LB.plist"
  [ -f "$P" ] || P="$(ls "$LA"/*"$J"*.plist 2>/dev/null | head -1)"
  echo "### launchd"; echo '```'
  if [ -n "$P" ] && [ -f "$P" ]; then
    LBL="$(/usr/libexec/PlistBuddy -c 'Print :Label' "$P" 2>/dev/null)"; echo "plist: ${P#$HOME/}（Label $LBL）"
    launchctl print "gui/$UIDN/$LBL" 2>&1 | grep -E 'state =|runs =|last exit code|path =|program =' | head -6
    /usr/libexec/PlistBuddy -c 'Print :StartCalendarInterval' "$P" 2>&1 | tr -s ' \n' ' ' | cut -c1-300; echo
    /usr/libexec/PlistBuddy -c 'Print :StartInterval' "$P" 2>&1 | head -1
    /usr/libexec/PlistBuddy -c 'Print :EnvironmentVariables' "$P" 2>&1 | grep -vE 'PATH|HOME|TOKEN|KEY|SECRET' | head -14
  else echo "plist が無い"; ls "$LA" 2>/dev/null | grep -i "$J" | head -3; ls "$LA" 2>/dev/null | grep -i disabled | grep -i follow | head; fi
  echo '```'
  echo "### ログの末尾（日付の入った行 12 行）"; echo '```'
  for f in "$L/$J.log" "$L/$J-err.log"; do [ -f "$f" ] && { echo "-- ${f#$HOME/}（最終更新 $(stat -f '%Sm' -t '%m-%d %H:%M' "$f")）"; grep -E '^\[?20[0-9]{2}-' "$f" | tail -12 | hide; }; done
  echo '```'
  echo "### 止める条件の行（スクリプト）"; echo '```'
  S="$W/scripts/$J.js"; [ -f "$S" ] || S="$(ls "$W"/scripts/*"$J"* 2>/dev/null | head -1)"
  if [ -n "$S" ] && [ -f "$S" ]; then echo "${S#$HOME/}"; grep -nE 'ratio|比率|RATIO|DAILY_CAP|return;|process\.exit|skip|止め|停止|hour|Hour|getHours|FORCE_RUN' "$S" | head -24 | hide; else echo "スクリプトが見つからない"; fi
  echo '```'
done
echo; echo "## 間隔の台帳（x-action-ledger.json）直近"; echo '```'
"$(command -v node || echo /usr/local/bin/node)" -e '
const fs=require("fs");try{const j=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));const a=j.events||j.log||j.actions||j;const rows=Array.isArray(a)?a:Object.values(a).flat();const by={};
for(const e of rows){const t=e.at||e.ts||e.t;const k=e.kind||e.type||"?";if(!t)continue;const d=new Date(new Date(t).getTime()+9*3600e3).toISOString().slice(0,10);const key=d+" "+k;by[key]=(by[key]||0)+1}
Object.keys(by).sort().slice(-24).forEach(k=>console.log("  "+k+"  "+by[k]));}catch(e){console.log("読めない: "+e.message)}' "$HOME/.openclaw/workspace/data/x-action-ledger.json" 2>&1
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
