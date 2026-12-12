#!/bin/bash
# x689（2026-12-12・読むだけ・$0）: 2027年に来日する海外アーティストの投稿に使う、公式の画像の在りかを探す。公式（Live Nation H.I.P.・東京ドーム・Udo Artists・radiohead2027.jp）のページから、og:image と、名前を含む画像・リンクを読んで一覧にする。画像はまだ取らない。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x689-artist-official-images.md"; mkdir -p "$RDIR"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
KW='bruno|maroon|bon.?jovi|radiohead|txt|tomorrow|iu|olivia|ブルーノ|マルーン|ボン|ラジオヘッド|レディオヘッド|TOMORROW|アイユー|オリヴィア'
{ echo "# 公式の画像の在りか（$(date '+%F %T') JST・読むだけ）"; echo
for U in "https://www.livenationhip.co.jp/all-events/maroon-5-tickets-ae618" "https://www.livenationhip.co.jp/" "https://www.tokyo-dome.co.jp/dome/event/" "https://radiohead2027.jp/" "https://udo.jp/concert/BonJovi" "https://udo.jp/"; do
  echo "## $U"; echo '```'
  H="$(curl -sL -m 25 -A "$UA" -w '\nHTTP=%{http_code}' "$U" 2>&1)"; echo "$H" | tail -1
  echo "$H" | grep -a -o -i -E '<meta[^>]+(og:image|twitter:image)[^>]+>' | head -4 | cut -c1-260
  echo "$H" | grep -a -o -i -E '<(img|a)[^>]+(src|href)="[^"]*"[^>]*>' | grep -a -i -E "$KW" | head -14 | cut -c1-260
  echo '```'; echo
done; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
