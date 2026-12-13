#!/bin/bash
# x711（2026-12-13・$0）: 来日まとめの 1 枚目に入れる、チャーリー・プースの公式の画像を取る。Live Nation H.I.P. の公式ページ（all-events から charlie-puth のリンクを探す）と、ぴあの記事・イベントページの og:image。画像は $OPS_REPORT_DIR/board/artist2027/ に置く。取れなければ取れた範囲を書いて止まる（推測で埋めない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x711-charlie-puth-image.md"; D="$RDIR/board/artist2027"; mkdir -p "$D"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
og() { curl -sL -m 25 -A "$UA" "$1" 2>/dev/null | grep -a -o -i -E '<meta[^>]+og:image"?[^>]*>' | head -1 | sed -E 's/.*content="([^"]+)".*/\1/'; }
get() { curl -sL -m 40 -A "$UA" -o "$D/$1" "$2" 2>/dev/null; printf '  %-24s %8s bytes  %s\n' "$1" "$(wc -c < "$D/$1" 2>/dev/null | tr -d ' ')" "$(file -b "$D/$1" 2>/dev/null | cut -c1-60)"; }
{ echo "# チャーリー・プースの公式画像（$(date '+%F %T') JST）"; echo; echo '```'
LN="$(curl -sL -m 30 -A "$UA" https://www.livenationhip.co.jp/all-events 2>/dev/null | grep -a -o -i -E 'href="[^"]*charlie-puth[^"]*"' | head -3)"
echo "all-events のリンク:"; echo "$LN"
U1="$(echo "$LN" | head -1 | sed -E 's/href="([^"]*)"/\1/')"
case "$U1" in http*) ;; /*) U1="https://www.livenationhip.co.jp$U1";; esac
if [ -n "$U1" ]; then I1="$(og "$U1")"; echo "livenation page: $U1"; echo "og: $I1"; [ -n "$I1" ] && get charlie-puth-ln.jpg "$I1"; fi
for P in https://lp.p.pia.jp/article/news/517555/index.html https://lp.p.pia.jp/event/music/470347/index.html; do I="$(og "$P")"; echo "$P og: $I"; done
I2="$(og https://lp.p.pia.jp/article/news/517555/index.html)"; [ -n "$I2" ] && get charlie-puth-pia.jpg "$I2"
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
