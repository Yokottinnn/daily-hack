#!/bin/bash
# x746（2026-12-20）: 投稿画面が昔の作りに戻り、ALT の入口（altTextWrapper）が見つからず予約投稿が止まった（x745）。post-via-playwright.js の ALT の箇所に「昔の作りの入口」と「保存ボタン endEditingButton」の代替を足し、すぐ X_DRYRUN で試す。投稿しない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; P="$W/scripts/post-via-playwright.js"; OUT="$RDIR/x746-patch-alt-classic.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# ALT 入口のパッチ（$(date '+%F %T') JST）"; echo; } > "$OUT"
if grep -q "x746-alt-classic" "$P"; then echo "もう当たっている" >> "$OUT"; else
cp "$P" "$P.bak-x746"
"$NODE_BIN" -e '
const fs=require("fs");const p=process.argv[1];let s=fs.readFileSync(p,"utf8");
const a=`if (!opened) throw new Error("ALT の入口が見つからない（"`;
const b=`const save = ed.locator(\x27button:has-text("保存")\x27).first();`;
if(!s.includes(a)||!s.includes(b)){console.log("目印が見つからない。変更しない");process.exit(1);}
s=s.replace(a,`/* x746-alt-classic: 昔の作りの入口 */ if (!opened) { const aw = page.locator(\x27[data-testid="altTextWrapper"]\x27).nth(i); if (await aw.count()) { await aw.click(); opened = true; } }\n          `+a);
s=s.replace(b,`const save = ed.locator(\x27[data-testid="endEditingButton"], button:has-text("保存")\x27).first();`);
fs.writeFileSync(p,s);console.log("書いた");' "$P" >> "$OUT" 2>&1
CHK="$RDIR/.x746-check.js"; cp "$P" "$CHK"; if "$NODE_BIN" --check "$CHK" >> "$OUT" 2>&1; then echo "構文 OK" >> "$OUT"; else echo "構文 NG。戻す" >> "$OUT"; cp "$P.bak-x746" "$P"; fi; rm -f "$CHK"
fi
IMGS="$(ls "$D"/x-xc-news-artists-2027/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
ALTF="$RDIR/.x746-alt.json"; printf '["dry-run alt 1","dry-run alt 2"]' > "$ALTF"; TXT="$(printf 'x746 dry-run' | base64 | tr -d '\n')"
echo "## 試し打ち（X_DRYRUN・投稿しない）" >> "$OUT"; echo '```' >> "$OUT"
( cd "$W" && X_DRYRUN=1 ALT_TEXTS_FILE="$ALTF" "$NODE_BIN" scripts/post-via-playwright.js "$TXT" "$IMGS" > "$RDIR/.x746-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$RDIR/.x746-dry.txt"; break; }; sleep 2; done )
tail -c 1800 "$RDIR/.x746-dry.txt" | sed "s#$HOME#~#g" >> "$OUT"; rm -f "$RDIR/.x746-dry.txt" "$ALTF"; echo '```' >> "$OUT"
echo "投稿していない。LLM 不使用・\$0。" >> "$OUT"; head -c 400 "$OUT"; exit 0
