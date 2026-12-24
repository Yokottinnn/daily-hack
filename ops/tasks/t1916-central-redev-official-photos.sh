#!/bin/bash
# **都心再開発の基盤記事に足す写真を、事業者の公式サイトから取る（t1916・読むだけ・ログインしない・$0）。**
# Commons に候補が無かった 5 地区の公式サイトの画像（og:image・img・srcset）を拾い、大きいものを最大 4 枚ずつ保存する。
# 保存先は $OPS_REPORT_DIR/t1916/<地区>-<n>.<拡張子>。サイズ（sips）と元 URL をレポートに書く。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1916"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-central-redev-official-photos.md"
DIR="$RDIR/$TID"
mkdir -p "$DIR"
{ echo "# 都心再開発の公式写真候補（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
SITES="toranomon|https://www.toranomonhills.com/ja/
azabudai|https://www.azabudai-hills.com/
nihonbashi|https://nihonbashi.tokyo-midtown.com/
torch|https://tokyotorch.jp/
yaesu|https://yaesu.tokyo-midtown.com/"
echo "$SITES" | while IFS='|' read -r KEY URL; do
  [ -n "$KEY" ] || continue
  echo "## $KEY — $URL" >> "$OUT"
  HTML="$DIR/$KEY.html"
  CODE="$(curl -sSL --max-time 25 -A "$UA" -o "$HTML" -w '%{http_code}' "$URL" 2>&1)"
  echo "- HTTP $CODE・$(wc -c < "$HTML" 2>/dev/null | tr -d ' ') bytes" >> "$OUT"
  [ "$CODE" = "200" ] || { echo >> "$OUT"; continue; }
  CANDS="$(/usr/bin/python3 - "$HTML" "$URL" <<'PY'
import re,sys,urllib.parse as u
html=open(sys.argv[1],encoding='utf-8',errors='replace').read(); base=sys.argv[2]
urls=[]
for m in re.finditer(r'(?:og:image"\s+content="|<img[^>]+?(?:src|data-src)="|url\(["\']?|srcset="|content=")([^"\')\s,]+\.(?:jpe?g|png|webp)[^"\')\s,]*)',html,re.I):
    urls.append(m.group(1))
seen=[];
for x in urls:
    a=u.urljoin(base,x.replace('&amp;','&'))
    if re.search(r'logo|icon|sprite|arrow|btn|banner_s|favicon|sns|noimage|thumb_s',a,re.I): continue
    if a not in seen: seen.append(a)
print('\n'.join(seen[:30]))
PY
)"
  N=0
  echo "$CANDS" | while read -r IMG; do
    [ -n "$IMG" ] || continue
    EXT="${IMG##*.}"; EXT="${EXT%%\?*}"
    TMP="$DIR/$KEY-try.$EXT"
    curl -sSL --max-time 25 -A "$UA" -e "$URL" -o "$TMP" "$IMG" 2>/dev/null || continue
    SZ="$(wc -c < "$TMP" 2>/dev/null | tr -d ' ')"
    [ "${SZ:-0}" -gt 60000 ] || { rm -f "$TMP"; continue; }
    W="$(sips -g pixelWidth "$TMP" 2>/dev/null | awk '/pixelWidth/{print $2}')"
    H="$(sips -g pixelHeight "$TMP" 2>/dev/null | awk '/pixelHeight/{print $2}')"
    if [ "${W:-0}" -ge 900 ] && [ "${H:-0}" -ge 500 ]; then
      N=$((N+1)); [ "$N" -le 4 ] || { rm -f "$TMP"; break; }
      mv "$TMP" "$DIR/$KEY-$N.$EXT"
      echo "- $KEY-$N.$EXT: ${W}x${H}・${SZ} bytes・元: $IMG" >> "$OUT"
    else
      rm -f "$TMP"
    fi
  done
  rm -f "$HTML"
  echo >> "$OUT"
done
echo "**読むだけ。LLM 不使用（\$0／回）。** ログインしていない公開ページの画像だけ。" >> "$OUT"
cat "$OUT"
exit 0
