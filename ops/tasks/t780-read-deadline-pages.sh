#!/bin/bash
# t780（2026-12-05・読むだけ・$0）: 期限つき比較記事 3 本（ふるさと納税12月・おせち2027・クリスマスマーケット）の公式ページを読み直す。
# 本文のテキストと、価格・在庫・締め切りの語を含む行を $OPS_REPORT_DIR/t780-deadline-pages.md に出す。投稿しない・ログインしない・何も書き換えない。
set -uo pipefail
OUT="${OPS_REPORT_DIR:-/tmp}/t780-deadline-pages.md"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Safari/537.36"
TMP="$(mktemp -d /tmp/t780.XXXXXX)"
URLS="
https://event.rakuten.co.jp/furusato/special/yearend/
https://event.rakuten.co.jp/furusato/special/yearend-delivery/
https://event.rakuten.co.jp/furusato/faq/
https://www.soumu.go.jp/main_sosiki/jichi_zeisei/czaisei/czaisei_seido/furusato/mechanism/procedure.html
https://shopping.yahoo.co.jp/promotion/event/seasonal/osechi/
https://store.shopping.yahoo.co.jp/bellunafoods/h1300-m4091-2002212.html
https://store.shopping.yahoo.co.jp/omo-san/7005yh.html
https://store.shopping.yahoo.co.jp/omo-san/7006yh.html
https://store.shopping.yahoo.co.jp/kouragumi/500007.html
https://store.shopping.yahoo.co.jp/itamaetamashii/234405.html
https://store.shopping.yahoo.co.jp/hisamatsu/2009071401.html
https://store.shopping.yahoo.co.jp/irodorinosato/702.html
https://store.shopping.yahoo.co.jp/egaotakumi/667-3101.html
https://tokyochristmas.net/
https://prtimes.jp/main/html/rd/p/000000082.000047941.html
https://prtimes.jp/main/html/rd/p/000000094.000047941.html
"
{
echo "# 期限つき比較記事 3 本の公式ページ（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
i=0
for u in $URLS; do
  i=$((i+1)); f="$TMP/p$i.html"
  code="$(curl -sS -L -A "$UA" -o "$f" -w '%{http_code}' --max-time 25 "$u" 2>&1)"
  echo; echo "## $u"; echo "HTTP $code / $(wc -c < "$f" | tr -d ' ') bytes"
  "$NODE_BIN" -e '
const fs=require("fs");const h=fs.readFileSync(process.argv[1],"utf8");
const m=h.match(/<main[\s\S]*?<\/main>/i)||h.match(/<article[\s\S]*?<\/article>/i)||[h];
const meta=[...h.matchAll(/"(price|availability|lowPrice|priceValidUntil)"\s*:\s*"?([^",}]+)/g)].map(x=>x[1]+"="+x[2]).slice(0,12);
if(meta.length)console.log("構造化データ: "+meta.join(" / "));
let t=m[0].replace(/<script[\s\S]*?<\/script>/gi,"").replace(/<style[\s\S]*?<\/style>/gi,"").replace(/<br\s*\/?>/gi,"\n").replace(/<\/(p|div|li|h\d|dt|dd|tr|td|th)>/gi,"\n").replace(/<[^>]+>/g," ").replace(/&nbsp;/g," ").replace(/&amp;/g,"&").replace(/&yen;/g,"¥").replace(/[ \t]+/g," ").split("\n").map(s=>s.trim()).filter(Boolean);
const key=/(締|早割|キャンセル|変更|お届け|配送|売り切れ|完売|在庫|終了|受付|振込|期間|開催|入場|チケット|日\)|月\d+日|\d+\/\d+)/;
console.log("```text");console.log(t.filter(s=>key.test(s)).join("\n").slice(0,3800));console.log("```");' "$f" 2>&1
done
rm -rf "$TMP"
} > "$OUT" 2>&1
head -c 300 "$OUT"
exit 0
