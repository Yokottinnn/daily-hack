#!/bin/bash
# x628（2026-12-07）: mutual-prune が 12/4〜12/6 に「外す候補 8 件・外した 0 件」を繰り返した理由を、その回のログの中身で読む（読むだけ・費用 $0・LLM 不使用）。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"
OUT="${OPS_REPORT_DIR:-/tmp}/x628-read-mutual-prune-zero.md"
{
echo "# mutual-prune が外せていない理由（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 12/5 09:19Z の回（候補 8・外した 0）の中身"; echo '```'
awk '/^\[2026-12-05T09:19:42/{f=1} f{print} /^\[2026-12-05T10:02:08/{exit}' "$L/mutual-prune.log" 2>/dev/null | grep -av '^\[.*見たプロフィール' | cut -c1-200 | sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | tail -60
echo '```'
echo; echo "## 12/6 09:01Z の回（候補 2・外した 0）の中身"; echo '```'
awk '/^\[2026-12-06T09:01:11/{f=1} f{print} /^\[2026-12-06T09:34:30/{exit}' "$L/mutual-prune.log" 2>/dev/null | cut -c1-200 | sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | tail -40
echo '```'
echo; echo "## 外した行（✂ の後に「外れた」が出たか）の日別件数"; echo '```'
grep -a '外れた' "$L/mutual-prune.log" 2>/dev/null | sed -E 's/^\[([0-9-]{10})T.*/\1/' | sort | uniq -c | tail -14
echo '```'
echo; echo "**何も押していない。LLM 不使用・\$0。**"
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
