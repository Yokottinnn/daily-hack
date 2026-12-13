#!/bin/bash
# x695（2026-12-13・$0）: 来日アーティストの残り（TXT・ボン・ジョヴィ・IU・オリヴィア・ディーン）の公式ページと画像を探す。TXT は公式サイト（txt-official.jp）の og:image を取る。ほかは、Udo Artists・東京ドームの催し物一覧・Time Out の記事から、公式の案内へのリンクを一覧にする（画像は取らず、在りかだけ）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x695-more-artist-official.md"; D="$RDIR/board/artist2027"; mkdir -p "$D"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
page() { curl -sL -m 25 -A "$UA" "$1" 2>/dev/null; }
{ echo "# 残りの公式（$(date '+%F %T') JST）"; echo
echo "## TXT 公式（txt-official.jp）"; echo '```'
H="$(page https://txt-official.jp/)"; echo "$H" | grep -a -o -i -E '<title>[^<]*</title>' | head -1
TO="$(echo "$H" | grep -a -o -i -E '<meta[^>]+og:image"?[^>]*>' | head -1 | sed -E 's/.*content="([^"]+)".*/\1/')"; echo "og: $TO"
[ -n "$TO" ] && { curl -sL -m 40 -A "$UA" -o "$D/txt.webp" "$TO"; printf '  txt.webp %s bytes %s\n' "$(wc -c < "$D/txt.webp" | tr -d ' ')" "$(file -b "$D/txt.webp" | cut -c1-50)"; }
echo "$H" | grep -a -o -i -E 'href="[^"]*(tokyo.?dome|ticket|news)[^"]*"' | sort -u | head -8; echo '```'; echo
echo "## Udo Artists（ボン・ジョヴィ）"; echo '```'
H="$(page https://www.udo.jp/)"; echo "$H" | grep -a -o -i -E "href=[\"'][^\"']*(bon|jovi)[^\"']*[\"']" | sort -u | head -8
echo "$H" | grep -a -o -i -E "<img[^>]+(bon|jovi)[^>]*>" | head -4 | cut -c1-250; echo '```'; echo
echo "## 東京ドームの催し物一覧（IU など）"; echo '```'
H="$(page https://www.tokyo-dome.co.jp/dome/event/)"; echo "$H" | grep -a -o -i -E '<(a|img)[^>]+(IU|アイユー|BonJovi|bon-jovi|TXT)[^>]*>' | head -10 | cut -c1-250; echo '```'; echo
echo "## Time Out（オリヴィア・ディーン）の記事にある外部リンク"; echo '```'
H="$(page 'https://www.timeout.com/tokyo/news/olivia-dean-is-bringing-her-the-art-of-loving-tour-to-yokohama-in-february-2027-111926')"
echo "$H" | grep -a -o -E 'href="https?://[^"]+"' | grep -a -v -i -E "timeout\.com|facebook|twitter|instagram|google|apple\.com/app" | sort -u | head -15
echo "$H" | grep -a -o -i -E '(February|Feb\.?) [0-9]{1,2}[^<]{0,40}' | head -5; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
