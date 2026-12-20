#!/bin/bash
# x748（2026-12-20）: 昔の作りの投稿画面は ALT の入口が 1 つで、編集画面が「次の画像」で送る形（x747）。2 枚目以降は入口を押したあと「次の画像」を i 回押してから、その画像の入力欄（altTextInput）に入れるよう x746 のパッチを直し、X_DRYRUN で 2 枚とも ALT が入るか試す。投稿しない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; P="$W/scripts/post-via-playwright.js"; OUT="$RDIR/x748-patch-alt-carousel.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# ALT カルーセル対応のパッチ（$(date '+%F %T') JST）"; echo; } > "$OUT"
if grep -q "x748-alt-carousel" "$P"; then echo "もう当たっている" >> "$OUT"; else
cp "$P" "$P.bak-x748"
"$NODE_BIN" -e '
const fs=require("fs");const p=process.argv[1];let s=fs.readFileSync(p,"utf8");
const old1=`/* x746-alt-classic: 昔の作りの入口 */ if (!opened) { const aw = page.locator(\x27[data-testid="altTextWrapper"]\x27).nth(i); if (await aw.count()) { await aw.click(); opened = true; } }`;
const new1=`/* x748-alt-carousel: 昔の作りは入口が 1 つ・編集画面は「次の画像」で送る */ if (!opened) { const aw = page.locator(\x27[data-testid="altTextWrapper"]\x27).first(); if (await aw.count()) { await aw.click(); opened = true; __cl = i; await page.waitForTimeout(2500); for (let k = 0; k < i; k++) { await page.locator(\x27button[aria-label="次の画像"]\x27).last().click().catch(() => {}); await page.waitForTimeout(900); } } }`;
const old2=`let opened = false;`;
const old3=`let box = ed.locator("textarea").first();`;
const new3=`let box = ed.locator("textarea").first(); if (__cl >= 0) { const tl = ed.locator(\x27textarea[data-testid="altTextInput"]\x27); const tc = await tl.count(); box = tc > i ? tl.nth(i) : tl.first(); }`;
for (const [k,v] of [["old1",old1],["old2",old2],["old3",old3]]) { if(!s.includes(v)){console.log("目印が見つからない: "+k);process.exit(1);} }
s=s.replace(old1,new1).replace(old2,`let opened = false; let __cl = -1;`).replace(old3,new3);
fs.writeFileSync(p,s);console.log("書いた");' "$P" >> "$OUT" 2>&1
CHK="$RDIR/.x748-check.js"; cp "$P" "$CHK"; if "$NODE_BIN" --check "$CHK" >> "$OUT" 2>&1; then echo "構文 OK" >> "$OUT"; else echo "構文 NG。戻す" >> "$OUT"; cp "$P.bak-x748" "$P"; fi; rm -f "$CHK"
fi
IMGS="$(ls "$D"/x-xc-news-artists-2027/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
ALTF="$RDIR/.x748-alt.json"; printf '["dry-run alt 1","dry-run alt 2"]' > "$ALTF"; TXT="$(printf 'x748 dry-run' | base64 | tr -d '\n')"
echo "## 試し打ち（X_DRYRUN・投稿しない）" >> "$OUT"; echo '```' >> "$OUT"
( cd "$W" && X_DRYRUN=1 ALT_TEXTS_FILE="$ALTF" "$NODE_BIN" scripts/post-via-playwright.js "$TXT" "$IMGS" > "$RDIR/.x748-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$RDIR/.x748-dry.txt"; break; }; sleep 2; done )
tail -c 1800 "$RDIR/.x748-dry.txt" | sed "s#$HOME#~#g" >> "$OUT"; rm -f "$RDIR/.x748-dry.txt" "$ALTF"; echo '```' >> "$OUT"
echo "投稿していない。LLM 不使用・\$0。" >> "$OUT"; head -c 500 "$OUT"; exit 0
