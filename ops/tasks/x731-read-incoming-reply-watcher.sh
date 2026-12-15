#!/bin/bash
# x731（2026-12-15・読むだけ・$0）: incoming-reply-watcher.js（自分の投稿に付いた返信へ自動で返す仕組み）を直すために読む。①ファイルの長さと主な関数 ②返信するか決める所（NEW replies・skip・generated [反応] の周り）③文面を作る指示（プロンプトの分類：反応 など）。他人のハンドルは伏せる。何も変えない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts/incoming-reply-watcher.js"; OUT="$RDIR/x731-incoming-reply-watcher.md"; mkdir -p "$RDIR"
{ echo "# incoming-reply-watcher.js を読む（$(date '+%F %T') JST・読むだけ）"; echo
echo "- 行数: $(wc -l < "$S" | tr -d ' ')"; echo
echo "## 関数と主な見出し"; echo '```'; grep -n "^async function\|^function\|^const .*= \(async \)\?(\|\[反応\]\|分類\|カテゴリ\|skip\|スキップ\|NG\|ng-filter\|spam\|営業\|広告" "$S" | cut -c1-170 | head -60; echo '```'; echo
echo "## 『generated』と『skip』の周り"; echo '```'
N="$(grep -n "generated \[" "$S" | head -1 | cut -d: -f1)"; [ -n "$N" ] && sed -n "$((N>70?N-70:1)),$((N+25))p" "$S" | cut -c1-190
echo '```'; echo
echo "## プロンプト（反応・分類を決める文）"; echo '```'
M="$(grep -n "反応" "$S" | head -1 | cut -d: -f1)"; [ -n "$M" ] && sed -n "$((M>12?M-12:1)),$((M+30))p" "$S" | cut -c1-200
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
