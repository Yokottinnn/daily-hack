#!/bin/bash
# x707（2026-12-13・読むだけ・$0）: 利用者のコメント「TXT よりチャーリー・プースなどのほうが有名では。調べ直して」への対応。Metropolis の「2027 年に来日する海外アーティスト」の一覧記事を全部読み、チャーリー・プース・KATSEYE ほか、日付・会場・値段の書いてあるものを抜き出す。個別の公演ページへのリンクがあれば、そこも読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x707-intl-artists-list.md"; mkdir -p "$RDIR"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
txt() { sed -E 's/<script[^>]*>[^<]*<\/script>//g; s/<[^>]+>/\n/g' | sed -E 's/&amp;/\&/g; s/&#8217;/'"'"'/g; s/&#8211;/-/g; s/^[[:space:]]+//' | grep -a -v '^$'; }
L="https://metropolisjapan.com/international-artists-japan/"
H="$(curl -sL -m 40 -A "$UA" "$L")"
{ echo "# 2027 年の来日一覧（$(date '+%F %T') JST・読むだけ）"; echo; echo "取得 $(echo "$H" | wc -c | tr -d ' ') バイト"; echo; echo "## 一覧記事の本文（先頭 220 行）"; echo '```'; echo "$H" | txt | sed -n 1,220p | cut -c1-260; echo '```'; echo
echo "## 個別ページへのリンク（チャーリー・KATSEYE ほか）"; echo '```'; echo "$H" | grep -a -o -E 'href="https://metropolisjapan.com/events/[^"]+"' | sort -u | head -60; echo '```'; echo
for K in charlie katseye; do U="$(echo "$H" | grep -a -o -E "https://metropolisjapan.com/events/[^\"]*$K[^\"]*" | head -1)"; echo "## $K の個別ページ: ${U:-見つからない}"; echo '```'; [ -n "$U" ] && curl -sL -m 30 -A "$UA" "$U" | txt | grep -a -i -E "20[0-9]{2}|dome|arena|hall|zepp|ticket|yen|¥|sale|on sale|Charlie|Katseye" | head -30 | cut -c1-240; echo '```'; echo; done; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
