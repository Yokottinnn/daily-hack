#!/bin/bash
# x655（2026-12-12）: x654 の DRYRUN で、添付は 2/2 通ったが ALT の入力欄が「見えない」で落ちた。編集画面を「〇〇を編集」で開くと先頭がトリミングの画面で、「画像の説明を編集」（代替）のタブを押さないと詳細の欄が出ない。タブを先に押すよう直し、もう一度 DRYRUN（投稿しない）。あわせて post-comment.js のページ作りの行を読む。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="$RDIR/x655-fix-alt-tab.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# ALT のタブを先に押す（$(date '+%F %T') JST）"; echo; echo '```'
W="$W" "$NODE_BIN" -e '
const fs=require("fs");const p=process.env.W+"/scripts/post-via-playwright.js";let s=fs.readFileSync(p,"utf8");fs.writeFileSync(p+".bak-x655",s);
const A="let box = ed.locator(\"textarea\").first();";
if(s.includes(A)&&!s.includes("x655:")){s=s.replace(A,"/* x655: 編集画面は先頭がトリミング。代替（画像の説明を編集）のタブを先に押す */ await ed.locator(\x27button[aria-label=\"画像の説明を編集\"]\x27).first().click().catch(() => {}); await page.waitForTimeout(1500);\n          "+A);fs.writeFileSync(p,s);console.log("タブ押しを追加");}else console.log("追加せず（もう在る or 行が違う）");' 2>&1
cp "$W/scripts/post-via-playwright.js" "$RDIR/.x655-check.js"
if "$NODE_BIN" --check "$RDIR/.x655-check.js" 2>&1; then echo "構文 OK"; else echo "構文エラー → 元に戻す"; cp "$W/scripts/post-via-playwright.js.bak-x655" "$W/scripts/post-via-playwright.js"; fi
rm -f "$RDIR/.x655-check.js"; echo '```'; echo
echo "## post-comment.js のページ作り"; echo '```'
grep -n -E 'newPage|pages\(\)|goto\(|connectOverCDP|page = ' "$W/scripts/post-comment.js" | cut -c1-200 | head -20
echo '```'; echo; echo "## DRYRUN（2 枚＋ALT・投稿しない）"; echo '```'; } > "$OUT" 2>&1
IMGS="$(ls "$D"/x-subway-station-ranking-2026/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
ALTF="$RDIR/.x655-alt.json"; printf '["x655 dry-run alt 1","x655 dry-run alt 2"]' > "$ALTF"
TXT="$(printf 'x655 dry-run' | base64 | tr -d '\n')"
( cd "$W" && X_DRYRUN=1 ALT_TEXTS_FILE="$ALTF" "$NODE_BIN" scripts/post-via-playwright.js "$TXT" "$IMGS" > "$RDIR/.x655-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$RDIR/.x655-dry.txt"; break; }; sleep 2; done )
tail -c 2500 "$RDIR/.x655-dry.txt" >> "$OUT"; rm -f "$RDIR/.x655-dry.txt" "$ALTF"
{ echo '```'; echo "投稿していない（X_DRYRUN）。LLM 不使用・\$0。"; } >> "$OUT"
head -c 1500 "$OUT"; exit 0
