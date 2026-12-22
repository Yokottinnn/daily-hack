#!/bin/bash
# x756（2026-12-22・読むだけ・$0）: 12/22 の来日アーティストの投稿はログに投稿番号が出ているのに、キューの行が承認待ちのまま。書き戻しの中身（.publish-artists-2027-writeback.js）と、キューの行の実物・ファイルの更新時刻を読む。何も書かない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; S="$W/scripts"; OUT="$RDIR/x756-read-writeback-gap.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 書き戻しの食い違い（$(date '+%F %T') JST・読むだけ）"; echo; echo "## 書き戻しスクリプト"; echo '```'; ls -la "$S"/.publish-artists-2027-writeback.js 2>&1 | cut -c1-140; sed -n 1,40p "$S/.publish-artists-2027-writeback.js" 2>&1 | cut -c1-200; echo '```'
echo; echo "## キューの行（artists・本文を除く）と更新時刻"; echo '```'; ls -la "$D/post_queue.json" | cut -c1-120
"$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const r=Array.isArray(q)?q:q.queue;const e=r.filter(x=>x&&/20261222-artists|20261219-artists/.test(x.id||""));e.forEach(x=>{const c={...x};delete c.text;delete c.thread_chain;delete c.alt_texts;console.log(JSON.stringify(c).slice(0,600))})' "$D/post_queue.json" 2>&1
echo '```'; echo; echo "## 書き戻しのログ行"; echo '```'; grep -a "\[wb\]" "$W/logs/publish-artists-2027-r2-oneshot.log" 2>&1 | tail -3 | cut -c1-200; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
