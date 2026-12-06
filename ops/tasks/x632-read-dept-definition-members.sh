#!/bin/bash
# x632（2026-12-07）: x631 の続き。① 経産省 商業動態統計の gaiyo.html から「百貨店」の定義（注1）の本文 ② 日本百貨店協会 /member/ の中身（店舗の一覧と住所があるか・件数）③ 一覧の店舗の住所が取れるリンクの形。読むだけ・費用 $0・LLM 不使用。
set -uo pipefail
OUT="${OPS_REPORT_DIR:-/tmp}/x632-read-dept-definition-members.md"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
T="$(mktemp -d /tmp/x632.XXXXXX)"
txt() { sed -E 's/<script[^>]*>.*<\/script>//g; s/<style[^>]*>.*<\/style>//g; s/<[^>]+>/ /g; s/&nbsp;/ /g' "$1" | tr -s ' \n\t' ' '; }
{
echo "# 百貨店の定義と会員一覧（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. 経産省 gaiyo.html の「（注1）」「百貨店とは」まわり"; echo '```'
curl -sSL --max-time 25 -A "$UA" -o "$T/meti.html" "https://www.meti.go.jp/statistics/tyo/syoudou/gaiyo.html"
txt "$T/meti.html" | grep -oE '.{0,40}(注1|（注１）|百貨店とは|百貨店＝|百貨店は).{0,420}' | head -8
echo '--- PDF（記入要領）へのリンク'; grep -oE 'href="[^"]*(youryou|kinyu)[^"]*\.pdf"' "$T/meti.html" | head -5
echo '```'
echo; echo "## 2. 日本百貨店協会 /member/ の本文（先頭 2,500 字）"; echo '```'
curl -sSL --max-time 25 -A "$UA" -o "$T/member.html" "https://www.depart.or.jp/member/"
txt "$T/member.html" | head -c 2500; echo
echo '```'
echo; echo "## 3. /member/ のリンク（店舗・会社の個別ページらしきもの 30 本）"; echo '```'
grep -oE 'href="[^"]+"' "$T/member.html" | sed -E 's/href="//; s/"$//' | grep -vE '\.(css|js|png|jpg|svg|gif)' | sort -u | head -60
echo '```'
echo; echo "## 4. 店舗の一覧が別のページ・PDF・CSV にあるか"; echo '```'
grep -oE 'href="[^"]*(\.pdf|\.csv|\.xlsx|store|shop|list|map)[^"]*"' "$T/member.html" | sort -u | head -20
echo '```'
} > "$OUT" 2>&1
rm -rf "$T"; head -c 300 "$OUT"; exit 0
