#!/bin/bash
# x680（2026-12-12・読むだけ・$0）: 新しい X（data-testid なし）に、フォロー・解除・返信・読み取りのスクリプト全部を一度に合わせるため、playwright-core の BrowserContext.newPage を読む（全スクリプト共通の入口に旧 testid の目印を付ける初期スクリプトを差し込めるか）。① playwright-core の場所と版 ② browserContext.js の newPage の行 ③ どのスクリプトがどの playwright を使っているか ④ 旧 testid の使用数の多い名前。何も変えない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"
OUT="$RDIR/x680-read-playwright-newpage.md"; mkdir -p "$RDIR"
{ echo "# playwright-core と旧 testid の使われ方（$(date '+%F %T') JST・読むだけ）"; echo
echo "## ① playwright-core の場所と版"; echo '```'
for d in "$W/node_modules/playwright-core" "$HOME/openclaw/node_modules/playwright-core" "$W/node_modules/playwright"; do [ -d "$d" ] && echo "$d  $(grep -m1 '"version"' "$d/package.json" 2>/dev/null)"; done
echo '```'; echo; echo "## ② BrowserContext の newPage"; echo '```'
for d in "$W/node_modules/playwright-core" "$HOME/openclaw/node_modules/playwright-core"; do [ -f "$d/lib/client/browserContext.js" ] && { echo "--- $d"; grep -n -E "newPage|addInitScript" "$d/lib/client/browserContext.js" | head -12; }; done
echo '```'; echo; echo "## ③ スクリプトが require する playwright（件数）"; echo '```'
grep -l -E "playwright" "$W"/scripts/*.js 2>/dev/null | while read f; do grep -m1 -o -E "require\(['\"]playwright(-core)?['\"]\)" "$f" | sed "s#^#$(basename $f) #"; done | awk '{print $2}' | sort | uniq -c
echo '```'; echo; echo "## ④ 旧 testid の使用回数（全スクリプト合計・上位 40）"; echo '```'
grep -h -o -E 'data-testid[\^\$]?=\\?"[A-Za-z_0-9-]+' "$W"/scripts/*.js "$W"/scripts/lib/*.js 2>/dev/null | sed -E 's/\\//' | sort | uniq -c | sort -rn | head -40
echo '```'; echo; echo "## ⑤ UserCell・tweet を使うスクリプト（フォロー・解除・返信・読み取り）"; echo '```'
grep -l -E 'UserCell|data-testid="tweet"|tweetText|User-Name|confirmationSheet' "$W"/scripts/*.js 2>/dev/null | while read f; do echo "$(basename $f) $(grep -c -E 'UserCell|data-testid="tweet"|tweetText|User-Name|confirmationSheet|-unfollow|-follow' "$f")"; done | sort -k2 -rn | head -30
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
