#!/bin/bash
# **AO 1 Point Slam 日本予選の PR TIMES リリース画像の原寸を取る（t1824・取るだけ・$0）。** t1823 は一覧用の縮小版（295x195）だったので、
# 画像の元の URL（クエリ無し）で原寸を取り直す。公開画像だけ。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1824"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-ao-images-1210.md"
DIR="$RDIR/wangan-1210e"
mkdir -p "$RDIR" "$DIR"
{ echo "# AO 1 Point Slam リリース画像の原寸（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
B="https://prcdn.freetls.fastly.net/release_image/169317"
for pair in \
  "28/169317-28-1538372b3c43aef8f657179f8c518d17-303x78.png" \
  "27/169317-27-32baebf67ca2875dcd44057259e92b06-1129x753.jpg" \
  "26/169317-26-46596f001126905d7d15f911a47d07b9-295x205.jpg" \
  "25/169317-25-faa0ede223345943af0e411426c3a763-800x450.png" \
  "21/169317-21-a04f6eed85b5a07b9e348a60d410d659-1185x1185.png" \
  "20/169317-20-0096d87852ff18cc88efa36e7423c34e-339x59.png" \
  "14/169317-14-245f087a492ac109cbebc4a5c6911acd-543x409.jpg" \
  "12/169317-12-5574c44919dee19ec856fe2c6f38cd74-523x348.jpg" \
  "11/169317-11-56fbbc617e3f7772c27ac31e4e669226-1235x824.jpg" \
  "10/169317-10-165da6835615eca2dc6d1f552065fc11-1201x800.jpg" \
  "9/169317-9-d320633cdd1a3811c449a7506b7f04df-1245x830.jpg" \
  "6/169317-6-c271646ba38f105ac3ff5223c01d1490-595x373.png" \
  "3/169317-3-9290c4f99d43dca130339b9698b766bc-576x158.png"; do
  f="${pair##*/}"
  code=$(curl -s -m 25 -o "$DIR/$f" -w '%{http_code}' -H 'Referer: https://prtimes.jp/' "$B/$pair")
  echo "- $f｜HTTP $code｜$(wc -c < "$DIR/$f" | tr -d ' ') bytes" >> "$OUT"
done
cat "$OUT"
