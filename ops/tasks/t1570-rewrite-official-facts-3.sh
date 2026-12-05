#!/bin/bash
# 比較記事リライト 2 回目（7 本）用: 公式ページの価格・販売状況の行を読むだけ（t1570・読むだけ・買わない・LLM 不使用）。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1570-rewrite-official-facts-3.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# 公式ページの価格・販売状況（t1570）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1570-read.py"
cat > "$PYF" <<'PYEOF'
import re,urllib.request,html,concurrent.futures as cf
URLS="""https://www.mhlw.go.jp/topics/2026/04/tp20260401-01.html
https://www.mhlw.go.jp/stf/seisakunitsuite/bunya/kenkou_iryou/iryouhoken/juuyou/otc.html
https://kenei-online.shop/products/healmild_lotion
https://www.kenei-pharm.com/healmild/products/
https://www.shinshin-yakuhin.co.jp/products/
https://lovot.life/pricing
https://store.lovot.life/buy
https://www.casio.com/jp/moflin/
https://store.ux-xu.com/products/qoobo
https://panasonic.jp/topics/2026/06/000001208.html
https://aibo.sony.jp/store/
https://panasonic.jp/wash/products/NA-LX129FL.html
https://panasonic.jp/wash/products/NA-SD10HCL/spec.html
https://kadenfan.hitachi.co.jp/wash/lineup/bd-stx130p/
https://kadenfan.hitachi.co.jp/wash/lineup/bd-cg80p/spec.html
https://www.toshiba-lifestyle.com/jp/laundries/tw-137xp6/spec/
https://jp.sharp/sentaku/products/es12x2/spec/
https://jp.sharp/sentaku/products/es8xs1/spec/
https://aqua-has.com/laundry/dx12b/
https://jp.sharp/range/products/axrs1d/spec/
https://panasonic.jp/range/products/NE-UBS10E/spec.html
https://panasonic.jp/range/products/NE-FS3E/spec.html
https://www.toshiba-lifestyle.com/jp/microwaves/er-d5000c/spec
https://kadenfan.hitachi.co.jp/range/lineup/mro-w1e/spec.html
https://jp.sharp/range/products/rewf277/spec/
https://www.irisohyama.co.jp/products/electrical-appliances/cooking-appliances/microwave-microwave-oven/steam-oven/steam-oven-18l
https://www.thanko.jp/view/item/000000004214
https://sun-s.work/products/eh32490-set
https://sun-s.work/products/rd9570
https://www.makita.co.jp/product/detail/?&model=CV202D
https://panasonic.jp/danbo/products/DS-FAS1200/spec.html
https://panasonic.jp/danbo/products/DS-FAN1200/spec.html
https://panasonic.jp/danbo/products/DS-FZX1200/spec.html
https://book.yamazen.co.jp/product/detail/I00008559
https://book.yamazen.co.jp/product/detail/I00003606
https://book.yamazen.co.jp/product/detail/I00003978
https://francfranc.com/products/1109100032795
https://mottole.jp/c/appliances/aw/mtl-e029
https://www.elaice.jp/products02/e-kairo-oval25/
https://hagoogi.com/products/hand-warmer-ot-96h""".split()
PAT=re.compile(r"円|販売終了|生産終了|終売|在庫|取扱|取り扱い|発売|キャンペーン|セール|まで|完売|SOLD|入荷")
H={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"}
def get(u):
    out=[]
    try:
        r=urllib.request.urlopen(urllib.request.Request(u,headers=H),timeout=15)
        code=r.status; b=r.read(1500000).decode("utf-8","ignore")
    except Exception as e:
        return u,["取得できず: %s %s"%(type(e).__name__,str(e)[:80])]
    m=re.search(r"(?is)<title[^>]*>(.*?)</title>",b)
    out.append("HTTP %s / title: %s"%(code,re.sub(r"\s+"," ",html.unescape(m.group(1))).strip()[:100] if m else "-"))
    b=re.sub(r"(?is)<(script|style|noscript)[^>]*>.*?</\1>"," ",b)
    b=re.sub(r"(?s)<[^>]+>","\n",b); b=html.unescape(b)
    seen=set()
    for l in b.split("\n"):
        l=re.sub(r"\s+"," ",l).strip()
        if 3<len(l)<150 and PAT.search(l) and l not in seen:
            seen.add(l); out.append(l)
            if len(out)>=16: break
    return u,out
with cf.ThreadPoolExecutor(6) as ex:
    for u,out in ex.map(get,URLS):
        print("## "+u)
        for l in out: print("- "+l)
        print()
PYEOF
"$PY" "$PYF" >> "$OUT" 2>&1
rm -f "$PYF"
cat "$OUT"
