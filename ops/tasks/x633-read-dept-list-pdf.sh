#!/bin/bash
# x633（2026-12-07）: x632 の続き。日本百貨店協会 /member/ の「files/list_jp.pdf」（百貨店 企業リスト）と、経産省の記入要領（丙調査票＝百貨店・スーパー用）から百貨店の定義を読む。読むだけ・費用 $0・LLM 不使用。
# PDF の文字は macOS 標準の PDFKit（osascript の JXA）で取る（pdftotext が無い前提）。全文は dept-map/ に置く（次のタスクで住所を読んで位置を出す）。
set -uo pipefail
OUT="${OPS_REPORT_DIR:-/tmp}/x633-read-dept-list-pdf.md"; DM="${OPS_REPORT_DIR:-/tmp}/dept-map"; mkdir -p "$DM"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
T="$(mktemp -d /tmp/x633.XXXXXX)"
pdftxt() { # pdf out
  osascript -l JavaScript -e 'ObjC.import("PDFKit"); ObjC.import("Foundation");
  var a=$.NSProcessInfo.processInfo.arguments; var p=ObjC.unwrap(a.objectAtIndex(a.count-2)); var o=ObjC.unwrap(a.objectAtIndex(a.count-1));
  var d=$.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(p)); if(!d){"NG"}else{ $(d.string).writeToFileAtomicallyEncodingError(o,true,$.NSUTF8StringEncoding,null); "pages="+d.pageCount }' "$1" "$2" 2>&1
}
{
echo "# 百貨店の企業リスト（PDF）と定義（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. 企業リスト list_jp.pdf"; echo '```'
curl -sSL --max-time 30 -A "$UA" -o "$T/list.pdf" -w '  HTTP %{http_code} %{size_download} bytes\n' "https://www.depart.or.jp/member/files/list_jp.pdf"
pdftxt "$T/list.pdf" "$T/list.txt"
wc -c "$T/list.txt" 2>&1 | sed 's/^/  /'
cp "$T/list.txt" "$DM/list_jp.txt" 2>/dev/null
head -c 3500 "$T/list.txt"
echo
echo '```'
echo; echo "## 2. 経産省 丙調査票（百貨店・スーパー）の記入要領から『百貨店』の定義"; echo '```'
curl -sSL --max-time 40 -A "$UA" -o "$T/otsu.pdf" -w '  HTTP %{http_code} %{size_download} bytes\n' "https://www.meti.go.jp/statistics/tyo/syoudou/gaiyo/pdf/chosahyo_otsu_2026_youryou.pdf"
pdftxt "$T/otsu.pdf" "$T/otsu.txt"
cp "$T/otsu.txt" "$DM/meti_otsu_youryou.txt" 2>/dev/null
tr -d '\n' < "$T/otsu.txt" | grep -oE '.{0,60}百貨店.{0,260}' | head -8
echo '```'
echo; echo "## 3. 会員ページの地方別の見出しと、各地方の店舗の数（HTML の中の a タグ）"; echo '```'
curl -sSL --max-time 25 -A "$UA" -o "$T/member.html" "https://www.depart.or.jp/member/"
for R in hokkaido tohoku kanto tyubu kinki tyugoku_shikoku kyusyu; do
  N="$(awk -v r="id=\"$R\"" 'index($0,r){f=1} f{print} ' "$T/member.html" | head -400 | grep -c 'href="http')"; echo "  $R 以降 400 行のうちリンク $N 本"
done
echo '```'
} > "$OUT" 2>&1
rm -rf "$T"; head -c 300 "$OUT"; exit 0
