#!/bin/bash
# x693（2026-12-13・$0）: 来日アーティストの投稿に使う、公式の画像を取る。取るのは公式のページが出している画像だけ（Live Nation H.I.P. のマルーン5・ブルーノ・マーズ、radiohead2027.jp のキービジュアル）。ほかの組（TXT・ボン・ジョヴィ・IU・オリヴィア・ディーン）は公式ページを探して og:image を一覧にする（取らない）。画像は $OPS_REPORT_DIR/board/artist2027/ に置く（reports/board/artist2027/ に出る）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x693-artist-key-visuals.md"; D="$RDIR/board/artist2027"; mkdir -p "$D"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
og() { curl -sL -m 25 -A "$UA" "$1" 2>/dev/null | grep -a -o -i -E '<meta[^>]+og:image"?[^>]*>' | head -1 | sed -E 's/.*content="([^"]+)".*/\1/'; }
get() { # name url
  curl -sL -m 40 -A "$UA" -o "$D/$1" "$2" 2>/dev/null; printf '  %-22s %8s bytes  %s\n' "$1" "$(wc -c < "$D/$1" 2>/dev/null | tr -d ' ')" "$(file -b "$D/$1" 2>/dev/null | cut -c1-60)"; }
{ echo "# 公式の画像を取る（$(date '+%F %T') JST）"; echo; echo '```'
M5="$(og https://www.livenationhip.co.jp/all-events/maroon-5-tickets-ae618)"; echo "maroon5 og: $M5"; [ -n "$M5" ] && get maroon5.jpg "$M5"
BM="$(og https://www.livenationhip.co.jp/all-events/bruno-mars-tickets-ae147754)"; echo "bruno og: $BM"; [ -n "$BM" ] && get bruno-mars.jpg "$BM"
get radiohead-main.webp "https://www.radiohead2027.jp/wp-content/themes/rh2027/images/main_pc_1021.webp"
echo; echo "## ほかの組の公式の候補（og:image の一覧だけ・取らない）"
for U in "https://www.udo.jp/" "https://udo.jp/concert/BonJovi" "https://www.udo.jp/concert/BonJovi" "https://www.livenationhip.co.jp/all-events" "https://olivia-dean.jp/" "https://www.universal-music.co.jp/olivia-dean/" "https://www.universal-music.co.jp/tomorrow-x-together/" "https://txt-official.jp/" "https://www.tokyo-dome.co.jp/dome/event/schedule.html"; do
  C="$(curl -sL -m 20 -A "$UA" -o /dev/null -w '%{http_code}' "$U" 2>/dev/null)"; echo "$U  HTTP=$C  og=$(og "$U")"; done
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
