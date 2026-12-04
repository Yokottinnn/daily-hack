#!/bin/bash
# x573（2026-12-04・読むだけ・$0）: x571（クリスマスマーケット 8 会場）が 2 回とも thread-main-exec で止まった。エラーの末尾（投稿の部分が返した中身）を読む。何も押さない。
set -uo pipefail
W="$HOME/.openclaw/workspace"; LOG="$W/logs/publish-xmas-market-hikaku2-oneshot.log"
OUT="${OPS_REPORT_DIR:-/tmp}/x573-read-xmas-market-fail.md"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(auth_token=|ct0=)[A-Za-z0-9]+/$1<伏せ>/g'; }
{
echo "# 8 会場が止まった理由（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo '```'
grep -n '"step":"thread-main-exec"' "$LOG" | while IFS= read -r l || [ -n "$l" ]; do printf '%s\n...\n%s\n\n' "$(printf '%s' "$l" | cut -c1-60)" "$(printf '%s' "$l" | tail -c 900)"; done
echo '```'
echo; echo "## 投稿の部分のログ（post-via-playwright の行）"; echo '```'
grep -n "post-via-playwright\]" "$LOG" | tail -n 30 | cut -c1-300
echo '```'
echo "**読むだけ（\$0）。**"
} 2>&1 | clean > "$OUT"
head -c 300 "$OUT"; exit 0
