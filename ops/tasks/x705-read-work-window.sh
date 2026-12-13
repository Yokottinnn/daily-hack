#!/bin/bash
# x705（2026-12-13・読むだけ・$0）: trend-detect.js は 181 秒かけて終わるのに候補 0 件になる。x700 の検索の確認（候補 8 件）との違いは、タブの開き方（lib/work-window.js の openWorkTab）にある疑い。そのソースを読み、補正（x-testid-shim）が入るかを見る。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x705-work-window.md"; mkdir -p "$RDIR"
{ echo "# work-window.js（$(date '+%F %T') JST・読むだけ）"; echo; echo '```'; wc -l "$W/scripts/lib/work-window.js" 2>/dev/null; sed -n 1,140p "$W/scripts/lib/work-window.js" 2>&1 | cut -c1-200; echo '```'; echo; echo "## shim を入れる口（browserContext.js）"; echo '```'; grep -c "x681-shim" "$W/node_modules/playwright-core/lib/client/browserContext.js"; grep -n "x681-shim" "$W/node_modules/playwright-core/lib/client/browserContext.js" | cut -c1-120; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
