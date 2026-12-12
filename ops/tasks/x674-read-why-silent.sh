#!/bin/bash
# x674（2026-12-12・読むだけ・$0）: 12/10〜12/12 の 3 日間、フォロー・解除・返信の記録が 0 件だった（x673）。各ログの 12/10 以降の行から、止まっている理由を読む。他人のハンドルは伏せる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"
OUT="$RDIR/x674-read-why-silent.md"; mkdir -p "$RDIR"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-230; }
{
echo "# 3 日間の沈黙の理由（$(date '+%F %T') JST・読むだけ・\$0）"; echo
for F in follow-balance badge-followback comment-warmup competitor-follower-follow mutual-prune follow-handle; do
  P="$L/$F.log"; [ -f "$P" ] || { echo "## $F: ログなし"; continue; }
  echo "## $F（最終更新 $(stat -f '%Sm' -t '%m-%d %H:%M' "$P" 2>/dev/null)）"; echo '```'
  echo "12/10 以降の行数: $(grep -a -c -E '2026-12-1[0-2]' "$P")"
  echo "--- 12/10 以降の末尾 18 行"
  grep -a -E '2026-12-1[0-2]' "$P" | tail -18 | red
  echo "--- 12/10 以降の異常語（Error/fail/skip/paced/halt/CDP/verify）の件数と最後の 4 行"
  grep -a -E '2026-12-1[0-2]' "$P" | grep -a -i -E 'error|fail|halt|cdp|verify|login|challenge|access|止め|見送' | tail -4 | red
  echo '```'; echo
done
echo "## Playwright の Assertion error（follow-balance の最後の出現）"; echo '```'
grep -a -n -B2 -A6 'Assertion error' "$L/follow-balance.log" 2>/dev/null | tail -24 | red
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
