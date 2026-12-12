#!/bin/bash
# x688（2026-12-12・読むだけ・$0）: (1) 返信の候補探し（trend-detect.js）が新しい画面で拾えない理由を、ソースの該当部分（画面を探す行）から読む。(2) x687 で再実行した follow-balance の結果（解除できたか）を読む。他人のハンドルは伏せる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts"; L="$W/logs"
OUT="$RDIR/x688-trend-detect-and-balance.md"; mkdir -p "$RDIR"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-250; }
{ echo "# trend-detect と解除の結果（$(date '+%F %T') JST）"; echo
echo "## follow-balance（x687 の再実行の結果）"; echo '```'
grep -a -E '2026-12-1[23]T(1[5-9]|2)|2026-12-13T' "$L/follow-balance.log" | grep -a -v "x-jitter" | tail -34 | red; echo '```'; echo
echo "## trend-detect.js: 画面を探す行"; echo '```'
wc -l "$S/trend-detect.js" 2>/dev/null
grep -a -n -E "goto\(|waitForSelector|querySelector|\\\$\\\$eval|locator\(|data-testid|article|search\?|f=live|url|candidates\.push" "$S/trend-detect.js" | head -60 | red; echo '```'; echo
echo "## trend-detect.js の直近のログ"; echo '```'
ls -t "$L" 2>/dev/null | grep -a -i -E "trend|comment" | head -5
for f in "$L/trend-detect.log" "$L/comment-warmup.log"; do [ -f "$f" ] && { echo "--- $f"; tail -12 "$f" | red; }; done; echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
