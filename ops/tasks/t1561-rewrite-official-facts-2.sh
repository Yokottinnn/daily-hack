#!/bin/bash
# 比較記事リライト用 2 回目: 生産終了・発売の前後の行と、国立美術館の料金改定を読むだけ（t1561・読むだけ・LLM 不使用）。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1561-rewrite-official-facts-2.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# 公式ページの前後の行（t1561）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1561-read.py"
cat > "$PYF" <<'PYEOF'
import sys,re,urllib.request,html
u=sys.argv[1]; pat=sys.argv[2]
req=urllib.request.Request(u,headers={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"})
try:
    b=urllib.request.urlopen(req,timeout=25).read().decode("utf-8","ignore")
except Exception as e:
    print("取得できず:",type(e).__name__,e); sys.exit(0)
b=re.sub(r"(?is)<(script|style|noscript)[^>]*>.*?</\1>"," ",b)
b=re.sub(r"(?s)<[^>]+>","\n",b); b=html.unescape(b)
ls=[re.sub(r"\s+"," ",l).strip() for l in b.split("\n")]
ls=[l for l in ls if l]
print("行数",len(ls))
shown=set();n=0
for i,l in enumerate(ls):
    if re.search(pat,l):
        for j in range(max(0,i-3),min(len(ls),i+4)):
            if j not in shown and len(ls[j])<200:
                shown.add(j);print(j,ls[j])
        print("--");n+=1
        if n>=8:break
PYEOF
run() { echo "## $1 （$2）" >> "$OUT"; "$PY" "$PYF" "$1" "$2" >> "$OUT" 2>&1; echo >> "$OUT"; }
run https://www.e-comtec.co.jp/0_recorder/zdr065.html "生産終了"
run https://www.e-comtec.co.jp/0_recorder/zdr-851r.html "生産終了"
run https://www.kenwood.com/jp/car/drive-recorders/products/drv-x80em/ "対応終了"
run https://kadenfan.hitachi.co.jp/clean/lineup/pv-bg1000r/ "発売"
run https://www.artmuseums.go.jp/2026/09/13310.html "円|改定|開始|から"
run https://www.ouj.ac.jp/about/campusmembers/ "無料|所蔵|団体"
run https://www.evenrealities.com/ja-JP/smart-glasses "12月26日|セール"
run https://www.makita.co.jp/product/detail/?&model=CL287FD "個人|モータユニット|円"
sleep 20
run https://www.sharkninja.jp/products/lc050j "円|クーポン|終了|まで"
rm -f "$PYF"
cat "$OUT"
