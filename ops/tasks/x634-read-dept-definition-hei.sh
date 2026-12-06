#!/bin/bash
# x634（2026-12-07）: x633 で取れた記入要領は「乙」（卸売・小売用）で百貨店の定義が無かった。丙調査票（百貨店・スーパー用＝chosahyo_he_2026_youryou.pdf）から『百貨店』の定義を読む。読むだけ・費用 $0・LLM 不使用。
set -uo pipefail
OUT="${OPS_REPORT_DIR:-/tmp}/x634-read-dept-definition-hei.md"; DM="${OPS_REPORT_DIR:-/tmp}/dept-map"; mkdir -p "$DM"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
T="$(mktemp -d /tmp/x634.XXXXXX)"
{
echo "# 百貨店の定義（丙調査票の記入要領）（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo '```'
curl -sSL --max-time 40 -A "$UA" -o "$T/he.pdf" -w '  HTTP %{http_code} %{size_download} bytes\n' "https://www.meti.go.jp/statistics/tyo/syoudou/gaiyo/pdf/chosahyo_he_2026_youryou.pdf"
osascript -l JavaScript -e 'ObjC.import("PDFKit"); ObjC.import("Foundation");
  var a=$.NSProcessInfo.processInfo.arguments; var p=ObjC.unwrap(a.objectAtIndex(a.count-2)); var o=ObjC.unwrap(a.objectAtIndex(a.count-1));
  var d=$.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(p)); if(!d){"NG"}else{ $(d.string).writeToFileAtomicallyEncodingError(o,true,$.NSUTF8StringEncoding,null); "pages="+d.pageCount }' "$T/he.pdf" "$T/he.txt" 2>&1
cp "$T/he.txt" "$DM/meti_he_youryou.txt" 2>/dev/null
echo "『百貨店』を含む行: $(grep -c '百貨店' "$T/he.txt" 2>/dev/null) 行"
echo '--- 定義の行（前後 6 行）'
grep -n -B2 -A6 -E '百貨店とは|百貨店の定義|百貨店（|百貨店：|百貨店:|売場面積|売り場面積' "$T/he.txt" 2>/dev/null | head -60
echo '```'
} > "$OUT" 2>&1
rm -rf "$T"; head -c 300 "$OUT"; exit 0
