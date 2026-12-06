#!/bin/bash
# x631（2026-12-07）: 利用者のコメント「日本中の百貨店がどこにあるかを日本地図の上でプロット。百貨店の定義を明確にして、全国に何箇所あるかを可視化」。
# 先に素材を読む（読むだけ・費用 $0・LLM 不使用）: ① 日本百貨店協会（depart.or.jp）のトップから「会員・店舗・統計・百貨店とは」へのリンク ② 経済産業省の商業動態統計の「百貨店」の定義 ③ 日本地図の GeoJSON の候補（ライセンスつき）。最上位ルール 20: 読んでから作る。
set -uo pipefail
OUT="${OPS_REPORT_DIR:-/tmp}/x631-read-dept-store-sources.md"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
T="$(mktemp -d /tmp/x631.XXXXXX)"
getp() { curl -sSL --max-time 25 -A "$UA" -o "$2" -w '  HTTP %{http_code} %{size_download} bytes  %{url_effective}\n' "$1" 2>&1; }
{
echo "# 百貨店の素材を読む（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. 日本百貨店協会のトップ（リンクのうち 会員・店舗・統計・百貨店 に関わるもの）"; echo '```'
getp "https://www.depart.or.jp/" "$T/depart.html"
grep -o '<a [^>]*href="[^"]*"[^>]*>[^<]\{1,40\}' "$T/depart.html" 2>/dev/null | sed -E 's/<a [^>]*href="([^"]*)"[^>]*>/\1 | /' | grep -E '会員|店舗|統計|百貨店|store|member|statistic|about|list' | sort -u | head -40
echo '```'
echo; echo "## 2. 会員・店舗の一覧ページを探す（候補の URL を順に当てる）"; echo '```'
for U in "https://www.depart.or.jp/member" "https://www.depart.or.jp/members" "https://www.depart.or.jp/store" "https://www.depart.or.jp/store_list" "https://www.depart.or.jp/about" "https://www.depart.or.jp/common_statistics"; do
  getp "$U" "$T/p.html" | head -1
  [ -s "$T/p.html" ] && sed -E 's/<[^>]+>/ /g' "$T/p.html" | tr -s ' \n\t' ' ' | grep -oE '.{0,80}(百貨店とは|店舗数|会員店|全国).{0,120}' | head -3
done
echo '```'
echo; echo "## 3. 経済産業省 商業動態統計の用語（百貨店の定義）"; echo '```'
getp "https://www.meti.go.jp/statistics/tyo/syoudou/gaiyo.html" "$T/meti.html" | head -1
sed -E 's/<[^>]+>/ /g' "$T/meti.html" 2>/dev/null | tr -s ' \n\t' ' ' | grep -oE '.{0,100}百貨店.{0,200}' | head -6
getp "https://www.meti.go.jp/statistics/tyo/syoudou/result-2/pdf/h2spec_keizai.pdf" "$T/meti.pdf" | head -1
echo '```'
echo; echo "## 4. 日本地図の GeoJSON の候補とライセンス"; echo '```'
getp "https://raw.githubusercontent.com/dataofjapan/land/master/japan.geojson" "$T/japan.geojson" | head -1
head -c 200 "$T/japan.geojson"; echo
getp "https://raw.githubusercontent.com/dataofjapan/land/master/README.md" "$T/readme.md" | head -1
grep -iE 'licen|ライセンス|出典|国土|gsi|地理院|public' "$T/readme.md" 2>/dev/null | head -8
getp "https://raw.githubusercontent.com/dataofjapan/land/master/LICENSE" "$T/lic" | head -1; head -5 "$T/lic" 2>/dev/null
echo '```'
echo; echo "## 5. 住所から位置を出す口（国土地理院の住所検索・鍵なし）の動作確認（1 件）"; echo '```'
curl -sS --max-time 20 "https://msearch.gsi.go.jp/address-search/AddressSearch?q=%E6%9D%B1%E4%BA%AC%E9%83%BD%E6%96%B0%E5%AE%BF%E5%8C%BA%E6%96%B0%E5%AE%BF3-14-1" 2>&1 | head -c 400; echo
echo '```'
# 地図データは手元に残す（次のタスクで使う）。レポートの隣の dept-map/ に置く
mkdir -p "${OPS_REPORT_DIR:-/tmp}/dept-map"; [ -s "$T/japan.geojson" ] && cp "$T/japan.geojson" "${OPS_REPORT_DIR:-/tmp}/dept-map/japan.geojson" && echo "japan.geojson を dept-map/ に置いた（$(wc -c < "$T/japan.geojson" | tr -d ' ') bytes）"
} > "$OUT" 2>&1
rm -rf "$T"; head -c 300 "$OUT"; exit 0
