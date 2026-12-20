#!/bin/bash
# x742（2026-12-20・読むだけ・$0）: 予約投稿が thread-main-exec で失敗する本当の理由。ログのエラー全文（base64 の本文を除く）と、post-via-playwright.js が使う画面の目印・shim の有無を読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x742-read-post-error-detail.md"; mkdir -p "$RDIR"
{ echo "# 投稿の失敗の詳細（$(date '+%F %T') JST・読むだけ）"; echo; echo "## 12/19 のエラー全文（引数の本文は伏せる）"; echo '```'
grep -a '"ok":false' "$W/logs/publish-artists-2027-oneshot.log" | tail -1 | sed -E 's/post-via-playwright\.js[^\\]*/post-via-playwright.js <引数略>/' | fold -w 200 | head -25
echo '```'; echo; echo "## post-via-playwright.js が使う目印と shim"; echo '```'
P="$W/scripts/post-via-playwright.js"; ls -la "$P" | cut -c1-120
grep -an "data-testid\|testid\|shim\|newPage\|waitForSelector\|exec" "$P" | head -40 | cut -c1-200
echo '```'; echo; echo "## 直近の座標（x-testid-shim の読み込み箇所）"; echo '```'
grep -rln "x-testid-shim" "$W/scripts" "$W/ops" "$HOME/.openclaw/workspace/lib" 2>/dev/null | head -8
echo '```'; } > "$OUT" 2>&1
head -c 200 "$OUT"; exit 0
