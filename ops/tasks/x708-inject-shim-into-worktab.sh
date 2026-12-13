#!/bin/bash
# x708（2026-12-13）: 返信の候補探しが本番で 0 件のままの原因＝trend-detect が使う openWorkTab（lib/work-window.js）は、CDP の Target.createTarget でタブを作るため、BrowserContext.newPage に入れた補正（x-testid-shim）が効かない（x705・x706）。openWorkTab が返す直前（page.on("dialog") の行の次）に、補正を addInitScript で入れる 1 ブロックを足す。元は .bak-x708。構文を確かめてから置く。そのあと trend-detect を 1 回（最大 220 秒）走らせて、候補の件数を読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; F="$W/scripts/lib/work-window.js"; OUT="$RDIR/x708-inject-shim.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# work-window.js への補正の追加（$(date '+%F %T') JST）"; echo '```'
if grep -q "x708-shim" "$F"; then echo "もう入っている"; else
  cp "$F" "$F.bak-x708"
  "$NODE_BIN" -e '
const fs=require("fs");const p=process.argv[1];let s=fs.readFileSync(p,"utf8");
const a=`  page.on("dialog", d => d.dismiss().catch(() => {}));\n`;
if(s.split(a).length!==2){console.log("該当の行が 1 か所に決まらない。変えない");process.exit(0);}
const add=a+`  /* x708-shim: Target.createTarget で作ったタブには BrowserContext.newPage の補正が効かないので、ここで入れる（新しい X の画面に旧い目印を付ける補正） */\n  try { const _shim = fs.readFileSync(require("os").homedir() + "/.openclaw/workspace/lib/x-testid-shim.js", "utf8"); await page.addInitScript(_shim); await page.evaluate(_shim).catch(() => {}); } catch (_) {}\n`;
fs.writeFileSync(p+".chk.js",s.replace(a,add));console.log("書き換え案を作った");' "$F" 2>&1
  if [ -f "$F.chk.js" ] && "$NODE_BIN" --check "$F.chk.js" 2>&1; then mv "$F.chk.js" "$F"; echo "書き換えた。元は $F.bak-x708"; else rm -f "$F.chk.js"; echo "構文が通らない。変えない"; fi
fi
grep -c "x708-shim" "$F"; echo '```'; echo; echo "## trend-detect を 1 回（最大 220 秒）"; echo '```'; } > "$OUT" 2>&1
cd "$W" || exit 0
T0=$(date +%s)
( "$NODE_BIN" scripts/trend-detect.js > "$RDIR/.x708.out" 2> "$RDIR/.x708.err" ) &
P=$!; while kill -0 $P 2>/dev/null && [ $(( $(date +%s) - T0 )) -lt 220 ]; do sleep 2; done
if kill -0 $P 2>/dev/null; then kill $P 2>/dev/null; sleep 1; kill -9 $P 2>/dev/null; echo "220 秒で打ち切った" >> "$OUT"; else echo "終わった" >> "$OUT"; fi
echo "経過 $(( $(date +%s) - T0 )) 秒" >> "$OUT"; echo "--- 標準エラー（末尾 10 行）" >> "$OUT"; tail -10 "$RDIR/.x708.err" | sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-200 >> "$OUT"
"$NODE_BIN" -e 'try{const t=require("fs").readFileSync(process.argv[1],"utf8").trim().split("\n").filter(l=>l.startsWith("{")).pop();const o=JSON.parse(t);console.log("候補 "+(o.candidates||[]).length+" 件");(o.candidates||[]).slice(0,3).forEach(c=>console.log(" - いいね "+c.like_count+" 経過 "+c.age_hours+"h"))}catch(e){console.log("出力が読めない")}' "$RDIR/.x708.out" >> "$OUT" 2>&1
rm -f "$RDIR/.x708.out" "$RDIR/.x708.err"; echo '```' >> "$OUT"
head -c 300 "$OUT"; exit 0
