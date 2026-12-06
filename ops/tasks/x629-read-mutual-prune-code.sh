#!/bin/bash
# x629（2026-12-07）: mutual-prune.js の「候補の作り方」と「フォロー中のボタンが無い」の判定部分を読む（読むだけ・費用 $0・LLM 不使用）。直す前に実物を見る（最上位ルール 20）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; S="$W/scripts"; D="$W/data"
OUT="${OPS_REPORT_DIR:-/tmp}/x629-read-mutual-prune-code.md"
F="$S/mutual-prune.js"; FB="$S/follow-balance.js"
{
echo "# mutual-prune.js を読む（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. 大きさと関連のファイル"; echo '```'
wc -l "$F" "$FB" 2>&1; ls -la "$D" | grep -iE 'mutual|notfollow|following|whitelist' | awk '{print $5, $6, $7, $8, $9}'
echo '```'
echo; echo "## 2. 『フォロー中のボタンが無い』の前後（mutual-prune.js・前 40 行〜後 20 行）"; echo '```'
N="$(grep -n 'フォロー中のボタンが無い' "$F" | head -1 | cut -d: -f1)"
if [ -n "$N" ]; then S0=$((N-40)); [ "$S0" -lt 1 ] && S0=1; sed -n "${S0},$((N+20))p" "$F" | cut -c1-210; else echo "文言が見つからない"; fi
echo '```'
echo; echo "## 3. 候補を集める部分（following の一覧をどこから取るか）"; echo '```'
grep -n -E 'following|フォロー中|snapshot|notfollow|getFollowing|scrape|goto\(' "$F" | cut -c1-200 | head -40
echo '```'
echo; echo "## 4. follow-balance.js が x591 で足した『開き直してもう一度待つ』部分（比べる用）"; echo '```'
M="$(grep -n 'x591' "$FB" | head -1 | cut -d: -f1)"
if [ -n "$M" ]; then S1=$((M-5)); [ "$S1" -lt 1 ] && S1=1; sed -n "${S1},$((M+45))p" "$FB" | cut -c1-210; else echo "x591 の印が見つからない"; fi
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
