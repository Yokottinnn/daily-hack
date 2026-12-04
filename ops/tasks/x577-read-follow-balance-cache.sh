#!/bin/bash
# x577（2026-12-05・読むだけ・$0）: フォロー比率 0.759 が下がらない理由を探す。follow-balance の外す候補 18 件のうち 15 件が「そもそもフォローしていない」だった（x564）。
# 一覧のキャッシュが古い（もう外した人が残っている）疑いを、キャッシュの日時・件数・集めるモードの設定とログで確かめる。何も押さない・Chrome に触らない。LLM 不使用。
set -uo pipefail
W="$HOME/.openclaw/workspace"; S="$W/scripts/follow-balance.js"; D="$W/data"; L="$W/logs"
OUT="${OPS_REPORT_DIR:-/tmp}/x577-read-follow-balance-cache.md"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(auth_token=|ct0=)[A-Za-z0-9]+/$1<伏せ>/g'; }
{
echo "# follow-balance の一覧のキャッシュを読む（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. キャッシュとして読んでいるファイル"; echo '```'
grep -n "CACHE\|FOLLOWING_FILE\|following-cache\|follow-balance-.*json\|MODE" "$S" | head -30 | cut -c1-220
echo '```'
echo; echo "## 2. data の中の follow-balance 系ファイル（日時・大きさ）"; echo '```'
ls -l "$D" 2>/dev/null | grep -i "follow" | awk '{print $6,$7,$8,$5,$9}'
echo '```'
echo; echo "## 3. 各ファイルの件数（JSON の配列・オブジェクトの長さ）"; echo '```'
for f in $(ls "$D" 2>/dev/null | grep -i "follow" | grep "\.json$"); do
  node -e 'try{const j=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const n=Array.isArray(j)?j.length:(j&&typeof j==="object"?Object.keys(j).length:-1);let t="";if(j&&!Array.isArray(j)&&typeof j==="object"){t=Object.keys(j).slice(0,6).join(",")}console.log(process.argv[2]+" : "+n+" 件 "+t)}catch(e){console.log(process.argv[2]+" : 読めない")}' "$D/$f" "$f" 2>&1 | cut -c1-200
done
echo '```'
echo; echo "## 4. 集める（collect）の設定と直近のログ"; echo '```'
ls "$HOME/Library/LaunchAgents" 2>/dev/null | grep -i "follow" | head
for p in "$HOME/Library/LaunchAgents/ai.openclaw.follow-balance.plist" "$HOME/Library/LaunchAgents/ai.openclaw.follow-balance-collect.plist"; do [ -f "$p" ] && { echo "--- $(basename "$p")"; grep -A1 "MODE\|StartInterval\|StartCalendarInterval\|Hour\|Minute" "$p" | head -30; }; done
echo '```'
echo; echo "## 5. ログの中の collect の行（直近）"; echo '```'
for lf in "$L"/follow-balance*.log; do [ -f "$lf" ] && { echo "--- $(basename "$lf")"; grep -n "collect\|集め\|一覧を読\|キャッシュ" "$lf" | tail -n 12 | cut -c1-240; }; done 2>&1 | clean
echo '```'
echo; echo "**読むだけ（\$0）。**"
} 2>&1 | clean > "$OUT"
head -c 300 "$OUT"; exit 0
