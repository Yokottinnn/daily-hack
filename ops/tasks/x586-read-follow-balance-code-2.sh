#!/bin/bash
# x586（2026-12-05・読むだけ・$0）: x585 の続き。一覧を集める scrapeList と、外す候補 cuts を作る部分、notFollowSet を使っている全行を読む。何も書き換えない。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; F="$W/scripts/follow-balance.js"
OUT="${OPS_REPORT_DIR:-/tmp}/x586-follow-balance-code-2.md"
{
echo "# follow-balance.js の続き（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## notFollowSet を使っている行"; echo '```'; grep -n 'notFollowSet' "$F" | cut -c1-220; echo '```'
echo; echo "## scrapeList の定義（先頭から 70 行）"; echo '```'
m="$(grep -n 'function scrapeList\|scrapeList *=' "$F" | head -1 | cut -d: -f1)"
[ -n "$m" ] && awk -v s="$m" -v e="$((m+70))" 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F" | cut -c1-230 || echo "見つからない"
echo '```'
echo; echo "## cuts に足している行の前後"; echo '```'
for n in $(grep -n 'cuts.push' "$F" | cut -d: -f1 | head -4); do echo "--- $n"; awk -v s="$((n-14))" -v e="$((n+3))" 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F" | cut -c1-230; done
echo '```'
echo; echo "## 候補を決める前に一覧をどう絞っているか（following をいじる行）"; echo '```'; grep -n 'following\b' "$F" | sed -n 1,40p | cut -c1-200; echo '```'
} 2>&1 | perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g' > "$OUT"
head -c 300 "$OUT"; exit 0
