#!/bin/bash
# x636（2026-12-07）: x635 で位置が取れなかった京都の 2 店（大丸京都店・髙島屋京都店）を、住所の書き方を変えて国土地理院の住所検索で取り直す。読むだけ・費用 $0・LLM 不使用。
set -uo pipefail
OUT="${OPS_REPORT_DIR:-/tmp}/x636-geocode-kyoto-two.md"
{
echo "# 京都の 2 店の位置を取り直す（$(date '+%Y-%m-%d %H:%M') JST・\$0）"; echo '```'
for Q in "京都市下京区四条通高倉西入立売西町79" "京都市下京区立売西町79" "京都市下京区四条通高倉西入" "京都府京都市下京区四条通高倉" "京都市下京区四条通河原町西入真町52" "京都市下京区真町52" "京都市下京区四条通河原町西入" "京都府京都市下京区四条河原町"; do
  R="$(curl -sS --max-time 15 -G "https://msearch.gsi.go.jp/address-search/AddressSearch" --data-urlencode "q=$Q" 2>&1 | head -c 260)"
  echo "[$Q]"; echo "  $R"
  sleep 1
done
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
