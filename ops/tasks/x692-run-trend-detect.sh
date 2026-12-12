#!/bin/bash
# x692（2026-12-13・読むだけ・$0）: 返信の候補探し（trend-detect.js）が「no candidates」のままになる理由を、実物で読む。(1) ソースの絞り込み部分（150〜225 行）。(2) 実際に 1 回走らせて、標準エラーと出力の頭を読む（読むだけの検出で、何も押さない・投稿しない）。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts"
OUT="$RDIR/x692-trend-detect.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-260; }
{ echo "# trend-detect の絞り込みと実行（$(date '+%F %T') JST・読むだけ）"; echo
echo "## ソース 150〜225 行"; echo '```'; sed -n 150,225p "$S/trend-detect.js" | red; echo '```'; echo
echo "## 実行（最大 150 秒で打ち切る）"; echo '```'
cd "$W" || exit 0
( "$NODE_BIN" scripts/trend-detect.js > "$RDIR/.x692.out" 2> "$RDIR/.x692.err" ) &
P=$!; i=0; while kill -0 $P 2>/dev/null && [ $i -lt 150 ]; do sleep 1; i=$((i+1)); done
kill $P 2>/dev/null; sleep 1; kill -9 $P 2>/dev/null
echo "経過 ${i} 秒"; echo "--- 標準エラー（末尾 40 行）"; tail -40 "$RDIR/.x692.err" | red
echo "--- 出力（頭 1500 字）"; head -c 1500 "$RDIR/.x692.out" | red
echo; echo "--- candidates の件数"; "$NODE_BIN" -e 'try{const t=require("fs").readFileSync(process.argv[1],"utf8").trim().split("\n").filter(l=>l.startsWith("{")).pop();const o=JSON.parse(t);console.log((o.candidates||[]).length)}catch(e){console.log("読めない: "+e.message)}' "$RDIR/.x692.out"
rm -f "$RDIR/.x692.out" "$RDIR/.x692.err"; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
