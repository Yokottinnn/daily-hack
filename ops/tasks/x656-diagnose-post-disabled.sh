#!/bin/bash
# x656（2026-12-12）: x654 の DRYRUN で、添付は 2/2 通ったが ALT の入力欄が「見えない」で落ちた。編集画面を「〇〇を編集」で開くと先頭がトリミングの画面で、「画像の説明を編集」（代替）のタブを押さないと詳細の欄が出ない。タブを先に押すよう直し、もう一度 DRYRUN（投稿しない）。あわせて post-comment.js のページ作りの行を読む。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="$RDIR/x656-fix-alt-tab.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 送信前の「ポスト」が押せない原因を読む（$(date '+%F %T') JST）"; echo; echo '```'
W="$W" "$NODE_BIN" -e '
const fs=require("fs");const p=process.env.W+"/scripts/post-via-playwright.js";let s=fs.readFileSync(p,"utf8");fs.writeFileSync(p+".bak-x656",s);
const A="try { await page.screenshot({ path: (process.env.HOME || \"/tmp\") + \"/.openclaw/workspace/logs/post-disabled-last.png\" }); } catch (_) {} // x570";
if(s.includes(A)&&!s.includes("dbg-x656")){const D="try { console.error(\"[dbg-x656] \" + JSON.stringify(await page.evaluate(() => ({ dialogs: document.querySelectorAll(\x27[role=\"dialog\"]\x27).length, ta: Array.from(document.querySelectorAll(\"textarea\")).map((e) => (e.getAttribute(\"aria-label\") || \"\") + \":\" + e.value.length), btns: Array.from(document.querySelectorAll(\"button\")).filter((b) => (b.innerText || \"\").trim() === \"ポスト\").map((b) => ({ tid: b.getAttribute(\"data-testid\"), dis: b.disabled, ad: b.getAttribute(\"aria-disabled\"), inDlg: !!b.closest(\x27[role=\"dialog\"]\x27) })) })))); } catch (_) {}\n      ";s=s.replace(A,D+A);fs.writeFileSync(p,s);console.log("診断の出力を追加");}else console.log("追加せず（行が違う or もう在る）");' 2>&1
cp "$W/scripts/post-via-playwright.js" "$RDIR/.x656-check.js"
if "$NODE_BIN" --check "$RDIR/.x656-check.js" 2>&1; then echo "構文 OK"; else echo "構文エラー → 元に戻す"; cp "$W/scripts/post-via-playwright.js.bak-x656" "$W/scripts/post-via-playwright.js"; fi
rm -f "$RDIR/.x656-check.js"; echo '```'; echo; echo "## DRYRUN（2 枚＋ALT・投稿しない）"; echo '```'; } > "$OUT" 2>&1
IMGS="$(ls "$D"/x-subway-station-ranking-2026/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
ALTF="$RDIR/.x656-alt.json"; printf '["x656 dry-run alt 1","x656 dry-run alt 2"]' > "$ALTF"
TXT="$(printf 'x656 dry-run' | base64 | tr -d '\n')"
( cd "$W" && X_DRYRUN=1 ALT_TEXTS_FILE="$ALTF" "$NODE_BIN" scripts/post-via-playwright.js "$TXT" "$IMGS" > "$RDIR/.x656-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$RDIR/.x656-dry.txt"; break; }; sleep 2; done )
tail -c 3500 "$RDIR/.x656-dry.txt" >> "$OUT"; rm -f "$RDIR/.x656-dry.txt" "$ALTF"
{ echo '```'; echo "投稿していない（X_DRYRUN）。LLM 不使用・\$0。"; } >> "$OUT"
head -c 1500 "$OUT"; exit 0
