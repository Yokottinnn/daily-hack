#!/bin/bash
# **公式サイトで見つけたロゴ 3 点（テレビ朝日・SUPER DARTS・CLAN QUEEN）を取ってくる（t1898・読むだけ・curl のみ）。** t1897 で住所が分かったもの。商標なので改変しない。取得元・取得日・バイト数を残す。
# 置き場: $OPS_REPORT_DIR/wangan-logos-1212/（ops/heartbeat に載る）。採るかはクラウド側で目で見て決める。
# ## 費用（最上位ルール 2-B）: LLM 不使用。**1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1898"
RDIR="${OPS_REPORT_DIR:-/tmp}"
D="$RDIR/wangan-logos-1212"
OUT="$RDIR/$TID-wangan-logos-get-1212.md"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36"
mkdir -p "$D"
{ echo "# 湾岸ニュースのロゴ 3 点の取得（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; echo "| ファイル | 取得元 | HTTP | バイト | 種類 |"; echo "| --- | --- | --- | --- | --- |"; } > "$OUT"
command -v curl >/dev/null 2>&1 || { echo "**curl が無い**" >> "$OUT"; cat "$OUT"; exit 0; }
get() {
  local name="$1" url="$2" ref="$3"
  local f="$D/$name"
  local code; code="$(curl -sS -A "$UA" -e "$ref" --max-time 20 -o "$f" -w '%{http_code}' "$url" 2>/dev/null || echo 000)"
  local sz; sz="$(wc -c < "$f" 2>/dev/null | tr -d ' ')"
  local ty; ty="$(file -b "$f" 2>/dev/null | cut -c1-60)"
  echo "| $name | $url | $code | ${sz:-0} | $ty |" >> "$OUT"
}
get "tv-asahi.svg" "https://www.tv-asahi.co.jp/Top24/assets/images/tvasahi.svg" "https://www.tv-asahi.co.jp/"
get "superdarts-yoko-2027.png" "https://www.dartslive.com/superdarts/ja/common/images/logo_yoko_2027.png" "https://www.dartslive.com/superdarts/ja/"
get "clanqueen-txt.png" "https://www.clanqueen.jp/assets/img/logo_txt.png" "https://www.clanqueen.jp/"
get "clanqueen-mark.png" "https://www.clanqueen.jp/assets/img/logo_mark.png" "https://www.clanqueen.jp/"
cat "$OUT"
