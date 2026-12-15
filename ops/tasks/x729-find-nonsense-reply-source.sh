#!/bin/bash
# x729（2026-12-15・読むだけ・$0）: 12/14 23:40 JST に出た意味の通らない返信（広告アカウントの投稿に「アタシのポストは『DAIBAKUSHOW』のチケット情報なんだけど…場違いじゃない？」）が、どの仕組みで作られたかを探す。①スクリプト・データの中で「場違い」「DAIBAKUSHOW」「アタシのポスト」を含む箇所 ②12/14 23:3x〜23:4x JST の各ログ ③相互解除（mutual-prune）の x722 後の実行ログ。他人のハンドルは伏せる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"; OUT="$RDIR/x729-nonsense-reply-source.md"; mkdir -p "$RDIR"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-230; }
{ echo "# 意味の通らない返信の出どころ（$(date '+%F %T') JST・読むだけ）"; echo
echo "## スクリプト・データで文面のかけらを含む場所"; echo '```'
grep -rIl "場違い" "$W/scripts" "$W/data" "$W/lib" 2>/dev/null | head -10
echo "--- アタシのポスト:"; grep -rIn "アタシのポスト" "$W/scripts" "$W/data" "$W/lib" 2>/dev/null | cut -c1-200 | head -8
echo '```'; echo
echo "## 12/14 23:30〜23:50 JST（UTC 14:30〜14:50）のログ行"; echo '```'
for f in "$L"/*.log; do n="$(grep -a -c "2026-12-14T14:[345]" "$f" 2>/dev/null | head -1)"; [ "${n:-0}" -gt 0 ] && { echo "== $(basename "$f") ($n 行)"; grep -a "2026-12-14T14:[345]" "$f" | head -8 | red; }; done
echo '```'; echo
echo "## mutual-prune（x722 のあと）"; echo '```'; tail -12 "$L/mutual-prune.log" 2>/dev/null | red; echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
