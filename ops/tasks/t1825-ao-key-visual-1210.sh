#!/bin/bash
# **AO 1 Point Slam 日本予選の特設ページのキービジュアルの元画像を取る（t1825・取るだけ・$0）。** og 画像（1200x630 に切り取られ、日付の行が欠ける）ではなく、
# 切り取り前の元画像（Jimdo のストレージ）と、特設ページの画像一覧を取る。公開画像だけ。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1825"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-ao-key-visual-1210.md"
DIR="$RDIR/wangan-1210f"
mkdir -p "$RDIR" "$DIR"
{ echo "# AO 1 Point Slam の元画像（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
ID="556000476/ea527f02-8095-4a70-8dab-7e31eac91869.png"
n=0
for u in \
  "https://storage.e.jimdo.com/image/$ID" \
  "https://storage.e.jimdo.com/cdn-cgi/image/quality=90,fit=scale-down,width=1600/image/$ID" \
  "https://storage.e.jimdo.com/cdn-cgi/image/quality=90,fit=contain,width=1200,height=1200,format=png/image/$ID" ; do
  n=$((n+1))
  code=$(curl -s -m 25 -L -o "$DIR/orig-$n.png" -w '%{http_code}' "$u")
  echo "- orig-$n.png｜HTTP $code｜$(wc -c < "$DIR/orig-$n.png" | tr -d ' ') bytes｜$u" >> "$OUT"
done
# 特設ページの HTML から Jimdo の画像 URL を全部拾う
curl -s -m 25 -L 'https://ao-1-point-slam-japan-1.jimdosite.com/' -o "$DIR/page.html"
echo "" >> "$OUT"
echo "## 特設ページの画像 URL" >> "$OUT"
grep -o 'https://[^"'"'"' )]*jimdo[^"'"'"' )]*\.\(png\|jpg\|jpeg\|webp\)' "$DIR/page.html" | sort -u | head -30 >> "$OUT"
rm -f "$DIR/page.html"
cat "$OUT"
