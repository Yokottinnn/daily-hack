#!/bin/bash
# x605（2026-12-06）: フォローを復活させるために、competitor-follower-follow.js の押す部分・follow-handle.js の 2 行目（間隔の決まり）・trend-detect.js の候補の取り方を読む。読むだけ・$0・LLM 不使用。
set -uo pipefail
W="$HOME/.openclaw/workspace"; S="$W/scripts"
OUT="${OPS_REPORT_DIR:-/tmp}/x605-read-follow-code.md"
{
echo "# フォローのコードを読む（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. follow-handle.js の 2 行目（全文）"; echo '```'; sed -n 2p "$S/follow-handle.js" | fold -w 200; echo '```'
echo; echo "## 2. competitor-follower-follow.js 100〜200 行"; echo '```'; sed -n 100,200p "$S/competitor-follower-follow.js" | sed -E 's/@[A-Za-z0-9_]{3,}/@<伏せ>/g' | cut -c1-210; echo '```'
echo; echo "## 3. hashtag-follow.js 92〜150 行"; echo '```'; sed -n 92,150p "$S/hashtag-follow.js" | cut -c1-200; echo '```'
echo; echo "## 4. trend-detect.js 先頭 70 行と candidates を作る行"; echo '```'; sed -n 1,70p "$S/trend-detect.js" | cut -c1-200; echo '...'; grep -nE 'candidates|MIN_|min_|threshold|score|likes|views|age' "$S/trend-detect.js" | cut -c1-200 | head -30; echo '```'
echo; echo "## 5. 競合の一覧（COMPETITORS・ハンドルは伏せる）"; echo '```'; grep -nE 'COMPETITORS|verified_followers|/followers' "$S/competitor-follower-follow.js" | sed -E 's/@[A-Za-z0-9_]{3,}/@<伏せ>/g; s/"[A-Za-z0-9_]{4,}"/"<伏せ>"/g' | cut -c1-200 | head -12; echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
