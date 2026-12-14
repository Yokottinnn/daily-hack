#!/bin/bash
# x720（2026-12-14・$0）: 福袋の投稿候補に使う、公式の画像を取る。HARIO（ネットショップの福袋特集・PR TIMES）とよーじや（PR TIMES）の og:image と、PR TIMES の本文中の画像の先頭数枚。取るのは公式のページが出している画像だけ。画像は $OPS_REPORT_DIR/board/fukubukuro/ に置く。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x720-fukubukuro-images.md"; D="$RDIR/board/fukubukuro"; mkdir -p "$D"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
og() { curl -sL -m 25 -A "$UA" "$1" 2>/dev/null | grep -a -o -i -E '<meta[^>]+og:image"?[^>]*>' | head -1 | sed -E 's/.*content="([^"]+)".*/\1/'; }
get() { curl -sL -m 40 -A "$UA" -o "$D/$1" "$2" 2>/dev/null; printf '  %-22s %8s bytes  %s\n' "$1" "$(wc -c < "$D/$1" 2>/dev/null | tr -d ' ')" "$(file -b "$D/$1" 2>/dev/null | cut -c1-50)"; }
{ echo "# 福袋の公式画像（$(date '+%F %T') JST）"; echo '```'
for P in "hario-shop|https://shop.hariocorp.co.jp/collections/luckybag2027" "hario-pr|https://prtimes.jp/main/html/rd/p/000000083.000068597.html" "yojiya-pr|https://prtimes.jp/main/html/rd/p/000000368.000068863.html"; do
  N="${P%%|*}"; U="${P#*|}"; I="$(og "$U")"; echo "$N og: $I"; [ -n "$I" ] && get "$N.jpg" "$I"
done
echo; echo "## PR TIMES 本文中の画像（HARIO）"
curl -sL -m 30 -A "$UA" "https://prtimes.jp/main/html/rd/p/000000083.000068597.html" 2>/dev/null | grep -a -o -E 'https://prtimes\.jp/i/[^"'"'"' )]+\.(jpg|jpeg|png)' | awk '!s[$0]++' | head -6 | nl | while read n u; do echo "$n $u"; get "hario-pr-$n.jpg" "$u"; done
echo; echo "## PR TIMES 本文中の画像（よーじや）"
curl -sL -m 30 -A "$UA" "https://prtimes.jp/main/html/rd/p/000000368.000068863.html" 2>/dev/null | grep -a -o -E 'https://prtimes\.jp/i/[^"'"'"' )]+\.(jpg|jpeg|png)' | awk '!s[$0]++' | head -6 | nl | while read n u; do echo "$n $u"; get "yojiya-pr-$n.jpg" "$u"; done
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
