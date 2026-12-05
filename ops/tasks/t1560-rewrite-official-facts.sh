#!/bin/bash
# 比較記事リライト用: 公式ページの価格・条件の行を読むだけ（t1560・読むだけ・買わない・LLM 不使用）。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1560-rewrite-official-facts.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# 公式ページの価格・条件（t1560）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1560-read.py"
cat > "$PYF" <<'PYEOF'
import sys,re,urllib.request,html
u=sys.argv[1]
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
seen=set();n=0
for l in ls:
    if re.search(r"円|価格|発売|終了|販売|期限|年限|在学|除籍|ドル|\$|¥|税込",l) and l not in seen and len(l)<220:
        seen.add(l);print("-",l);n+=1
        if n>=45:break
PYEOF
URLS="
https://www.ouj.ac.jp/admission/gakubu/tuition/
https://www.ouj.ac.jp/gakubu/about/type/
https://www.ouj.ac.jp/help/faq/01/
https://www.ouj.ac.jp/about/campusmembers/
https://www.adobe.com/jp/creativecloud/plans.html
https://www.apple.com/jp-edu/store
https://www.meta.com/jp/ai-glasses/rx-lenses/
https://www.evenrealities.com/ja-JP/smart-glasses
https://www.evenrealities.com/ja-JP/products/g2-a
https://jp.rokid.com/products/rokid-glasses
https://jp.rokid.com/products/lens-service-voucher
https://www.sharkninja.jp/products/lc050j
https://www.sharkninja.jp/products/lc900j
https://kadenfan.hitachi.co.jp/clean/lineup/pv-bg1000r/
https://panasonic.jp/soji/products/MC-NX600KM.html
https://www.dyson.co.jp/vacuum-cleaners/powerbroom/pencilvac/fluffycones
https://www.makita.co.jp/product/detail/?&model=CL287FD
https://www.e-comtec.co.jp/0_recorder/zdr065.html
https://www.e-comtec.co.jp/0_recorder/zdr-851r.html
https://www.yupiteru.co.jp/products/drive_recorder/y-3300/
https://jpn.pioneer/ja/carrozzeria/recorder_sd/vrec-dz810d-2/
https://www.cellstar.co.jp/products/recorder/cs/cs-n210.html
https://www.kenwood.com/jp/car/drive-recorders/products/drv-x80em/
https://www.alpine.co.jp/products/d-mirror/DVR-DM1200A2-IC
"
for u in $URLS; do
  echo "## $u" >> "$OUT"
  "$PY" "$PYF" "$u" >> "$OUT" 2>&1
  echo >> "$OUT"
done
rm -f "$PYF"
cat "$OUT"
