#!/bin/bash
# x706（2026-12-13・読むだけ・$0）: (1) work-window.js の後半（タブを掴んで返す部分）を読み、補正を入れる場所を決める。(2) 利用者のコメント「TXT よりチャーリー・プースなどのほうが有名では。調べ直して」に対応するため、2027 年に来日する海外アーティストの一覧（Metropolis の 2027 来日まとめ）と、チャーリー・プース・KATSEYE などの日本公演の情報を読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x706-worktab-and-charlie.md"; mkdir -p "$RDIR"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
txt() { curl -sL -m 30 -A "$UA" "$1" 2>/dev/null | sed -E 's/<script[^>]*>.*<\/script>//g; s/<style[^>]*>.*<\/style>//g; s/<[^>]+>/\n/g' | sed -E 's/&amp;/\&/g; s/&#8217;/'"'"'/g; s/^[[:space:]]+//' | grep -a -v '^$'; }
{ echo "# work-window の後半と来日一覧（$(date '+%F %T') JST・読むだけ）"; echo; echo "## work-window.js 80〜117 行"; echo '```'; sed -n 80,117p "$W/scripts/lib/work-window.js" | cut -c1-200; echo '```'; echo
echo "## Metropolis: 2027 年に来日する海外アーティスト（一覧記事）"; echo '```'
for U in "https://metropolisjapan.com/international-artists-japan-2027/" "https://metropolisjapan.com/entertainment/international-artists-coming-to-japan-in-2027/"; do R="$(txt "$U" | head -400)"; if [ -n "$R" ]; then echo "URL: $U"; echo "$R" | grep -a -i -E "charlie|puth|katseye|seal|megadeth|vulfpeck|dave matthews|dome|arena|budokan|Jan |Feb |Mar |Apr |May |Jun |2027" | head -60; break; fi; done; echo '```'; echo
echo "## Charlie Puth の日本公演（Metropolis など）"; echo '```'
for U in "https://metropolisjapan.com/events/charlie-puth-tokyo/" "https://metropolisjapan.com/events/charlie-puth-japan-tour-2027/" "https://www.timeout.com/tokyo/news/charlie-puth-is-coming-to-japan-in-2027"; do C="$(curl -sL -m 20 -A "$UA" -o /dev/null -w '%{http_code}' "$U")"; echo "$U HTTP=$C"; done
curl -sL -m 30 -A "$UA" "https://www.google.com/search?q=Charlie+Puth+Japan+2027+tour+Tokyo&hl=en" 2>/dev/null | grep -a -o -i -E "Charlie Puth[^<]{0,160}(Tokyo|Japan|Zepp|Arena|Dome)[^<]{0,120}" | head -8
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
