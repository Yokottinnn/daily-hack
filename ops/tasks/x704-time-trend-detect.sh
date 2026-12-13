#!/bin/bash
# x704（2026-12-13・読むだけ・$0）: 返信ジョブが毎回ちょうど 3 分で「no candidates」になる理由。comment-orchestrator.sh の候補を取る部分（30〜50 行）を読み、trend-detect.js を最大 280 秒で走らせて、かかった秒数・候補の件数・標準エラーを読む（何も押さない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts"; OUT="$RDIR/x704-time-trend-detect.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-230; }
{ echo "# trend-detect の所要時間（$(date '+%F %T') JST・読むだけ）"; echo; echo "## comment-orchestrator.sh 26〜52 行"; echo '```'; sed -n 26,52p "$S/comment-orchestrator.sh" | red; echo '```'; echo
echo "## trend-detect.js の定数と HASHTAGS・COMPETITORS の数"; echo '```'; grep -a -n -E "EARLY_EXIT_COUNT|PER_ITEM_TIMEOUT_MS|MIN_LIKES" "$S/trend-detect.js" | head -6 | red
"$NODE_BIN" -e 'const s=require("fs").readFileSync(process.argv[1],"utf8");const h=s.match(/const HASHTAGS = \[([\s\S]*?)\];/);const c=s.match(/const COMPETITORS = \[([\s\S]*?)\];/);console.log("HASHTAGS "+(h?(h[1].match(/"/g)||[]).length/2:"?")+" 個 / COMPETITORS "+(c?(c[1].match(/"/g)||[]).length/2:"?")+" 件")' "$S/trend-detect.js"; echo '```'; echo
echo "## 実行（最大 280 秒）"; echo '```'; } > "$OUT" 2>&1
cd "$W" || exit 0
T0=$(date +%s)
( "$NODE_BIN" scripts/trend-detect.js > "$RDIR/.x704.out" 2> "$RDIR/.x704.err" ) &
P=$!; while kill -0 $P 2>/dev/null && [ $(( $(date +%s) - T0 )) -lt 280 ]; do sleep 2; done
if kill -0 $P 2>/dev/null; then kill $P 2>/dev/null; sleep 1; kill -9 $P 2>/dev/null; echo "280 秒で打ち切った（まだ終わっていない）" >> "$OUT"; else echo "終わった" >> "$OUT"; fi
echo "経過 $(( $(date +%s) - T0 )) 秒" >> "$OUT"; echo "--- 標準エラー（末尾 20 行）" >> "$OUT"; tail -20 "$RDIR/.x704.err" | red >> "$OUT"
"$NODE_BIN" -e 'try{const t=require("fs").readFileSync(process.argv[1],"utf8").trim().split("\n").filter(l=>l.startsWith("{")).pop();const o=JSON.parse(t);console.log("候補 "+(o.candidates||[]).length+" 件")}catch(e){console.log("出力が読めない（打ち切りか未完）")}' "$RDIR/.x704.out" >> "$OUT" 2>&1
rm -f "$RDIR/.x704.out" "$RDIR/.x704.err"; echo '```' >> "$OUT"
head -c 300 "$OUT"; exit 0
