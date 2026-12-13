#!/bin/bash
# x696（2026-12-13・$0）: 返信の候補が 0 件になる原因（新しい X の投稿には <time datetime> が無く、trend-detect が「投稿から時間が経ちすぎ」と判断して全部捨てる）を直した目印の文を Mac に置き、trend-detect を 1 回走らせて候補が出るかを読む（読むだけ・何も押さない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x696-shim-time.md"; mkdir -p "$RDIR" "$W/lib"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"; REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-230; }
{ echo "# 時刻の足し込みと候補探し（$(date '+%F %T') JST）"; echo '```'
git -C "$REPO" fetch -q origin main 2>/dev/null || true
git -C "$REPO" show origin/main:ops/data/x-testid-shim.js > "$RDIR/.x696-shim.js" 2>/dev/null
if [ -s "$RDIR/.x696-shim.js" ] && grep -q "x696" "$RDIR/.x696-shim.js" && "$NODE_BIN" --check "$RDIR/.x696-shim.js" 2>&1; then cp "$W/lib/x-testid-shim.js" "$W/lib/x-testid-shim.js.bak-x696" 2>/dev/null; cp "$RDIR/.x696-shim.js" "$W/lib/x-testid-shim.js"; echo "置いた（$(wc -c < "$W/lib/x-testid-shim.js" | tr -d ' ') バイト）"; else echo "新しい版が取れない・構文エラー。置かない"; fi
rm -f "$RDIR/.x696-shim.js"; echo '```'; echo; echo "## trend-detect を 1 回（最大 150 秒）"; echo '```'
cd "$W" || exit 0
( "$NODE_BIN" scripts/trend-detect.js > "$RDIR/.x696.out" 2> "$RDIR/.x696.err" ) &
P=$!; i=0; while kill -0 $P 2>/dev/null && [ $i -lt 150 ]; do sleep 1; i=$((i+1)); done
kill $P 2>/dev/null; sleep 1; kill -9 $P 2>/dev/null
echo "経過 ${i} 秒"; echo "--- 標準エラー（末尾 15 行）"; tail -15 "$RDIR/.x696.err" | red
echo "--- candidates の件数と先頭 3 件（本文は 40 字まで）"
"$NODE_BIN" -e 'try{const t=require("fs").readFileSync(process.argv[1],"utf8").trim().split("\n").filter(l=>l.startsWith("{")).pop();const o=JSON.parse(t);console.log("件数 "+(o.candidates||[]).length);(o.candidates||[]).slice(0,3).forEach(c=>console.log(" - いいね "+c.like_count+" 経過 "+c.age_hours+"h 「"+String(c.text).replace(/\s+/g," ").slice(0,40)+"」"))}catch(e){console.log("読めない: "+e.message)}' "$RDIR/.x696.out" | red
rm -f "$RDIR/.x696.out" "$RDIR/.x696.err"; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
