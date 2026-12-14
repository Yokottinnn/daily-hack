#!/bin/bash
# **Commons の写真の撮影者名を読む（t1886・読むだけ・$0）。** パーソナルジム比較記事の表紙（CC BY-SA 4.0）の撮影者を、記事に書き足すため。
# 費用: 1 回 $0・1 日 $0・1 か月 $0（1 回きり・AI 不使用）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; mkdir -p "$RDIR"
OUT="$RDIR/t1886-commons-author-dumbbells.md"
{
  echo "# Commons の撮影者（t1886・\$0）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo
  curl -sS -m 30 -A 'dailyhack-blog/1.0' 'https://commons.wikimedia.org/w/api.php?action=query&titles=File:Dumbbells_on_rack_20180112.jpg&prop=imageinfo&iiprop=extmetadata&format=json' | head -c 3000
  echo
} > "$OUT" 2>&1
cat "$OUT"
