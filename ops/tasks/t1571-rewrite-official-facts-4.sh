#!/bin/bash
# 比較記事リライト 2 回目: t1570 で取れなかったもの・前後の行が要るものを読み直す（t1571・読むだけ・買わない・LLM 不使用）。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1571-rewrite-official-facts-4.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# 公式ページの前後の行（t1571）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1571-read.py"
cat > "$PYF" <<'PYEOF'
import re,time,urllib.request,html,concurrent.futures as cf
# (url, 探す語, 前後の行数)
T=[
("https://www.irisohyama.co.jp/products/electrical-appliances/cooking-appliances/microwave-microwave-oven/steam-oven/steam-oven-18l","生産終了|MO-F1808|在庫|販売",4),
("https://www.mhlw.go.jp/topics/2026/04/tp20260401-01.html","ヘパリン類似物質ローション|ヒルドイドローション|適用",1),
("https://kenei-online.shop/products/healmild_lotion","円|在庫|送料",2),
("https://store.ux-xu.com/products/qoobo","円|在庫|SOLD|売り切れ",2),
("https://sun-s.work/products/eh32490-set","円|在庫|SOLD|売り切れ",2),
("https://sun-s.work/products/rd9570","円|在庫|SOLD|売り切れ",2),
("https://hagoogi.com/products/hand-warmer-ot-96h","円|在庫|SOLD|売り切れ",2),
("https://francfranc.com/products/1109100032795","円|在庫|SOLD|売り切れ|完売",2),
("https://store.lovot.life/buy","キャンペーン|6ヶ月|7ヶ月",3),
("https://www.casio.com/jp/moflin/","クーポン|PE-M10|PE-M11|円",3),
("https://aibo.sony.jp/store/","販売終了|ERS-1000|受付|完売",3),
("https://www.thanko.jp/view/item/000000004214","円|在庫|SOLD|品切れ",1),
("https://www.makita.co.jp/product/detail/?&model=CV202D","円|標準価格|在庫",1),
("https://panasonic.jp/wash/products/NA-LX129FL.html","円|在庫|生産終了",1),
("https://www.panasonic.com/jp/consumer/laundry/drum.html","円|NA-LX129|発売",1),
("https://panasonic.jp/danbo/products/DS-FAS1200/spec.html","円|在庫|生産終了|防滴",1),
("https://panasonic.jp/danbo/products/DS-FAN1200/spec.html","円|在庫|生産終了|防滴",1),
("https://panasonic.jp/danbo/products/DS-FZX1200/spec.html","円|在庫|生産終了",1),
("https://panasonic.jp/range/products/NE-UBS10E/spec.html","円|在庫|生産終了",1),
("https://book.yamazen.co.jp/product/detail/I00003978","型番|DSF|生産|終了|販売",1),
]
H={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"}
def fetch(u):
    for k in range(2):
        try:
            r=urllib.request.urlopen(urllib.request.Request(u,headers=H),timeout=12)
            raw=r.read(1500000)
            for enc in ("utf-8","cp932"):
                try: return r.status,raw.decode(enc)
                except Exception: pass
            return r.status,raw.decode("utf-8","ignore")
        except Exception as e:
            err="%s %s"%(type(e).__name__,str(e)[:70])
            if "429" in err and k==0: time.sleep(15); continue
            return 0,err
    return 0,err
def run(t):
    u,pat,w=t
    code,b=fetch(u)
    if code==0: return u,["取得できず: "+b]
    m=re.search(r"(?is)<title[^>]*>(.*?)</title>",b)
    out=["HTTP %s / title: %s"%(code,re.sub(r"\s+"," ",html.unescape(m.group(1))).strip()[:90] if m else "-")]
    b=re.sub(r"(?is)<(script|style|noscript)[^>]*>.*?</\1>"," ",b)
    b=re.sub(r"(?s)<[^>]+>","\n",b); b=html.unescape(b)
    ls=[re.sub(r"\s+"," ",l).strip() for l in b.split("\n")]; ls=[l for l in ls if l]
    shown=set(); n=0
    for i,l in enumerate(ls):
        if re.search(pat,l):
            for j in range(max(0,i-w),min(len(ls),i+w+1)):
                if j not in shown and len(ls[j])<140:
                    shown.add(j); out.append("%d %s"%(j,ls[j]))
            out.append("--"); n+=1
            if n>=7: break
    return u,out
with cf.ThreadPoolExecutor(5) as ex:
    for u,out in ex.map(run,T):
        print("## "+u)
        for l in out: print(l)
        print()
PYEOF
"$PY" "$PYF" >> "$OUT" 2>&1
rm -f "$PYF"
cat "$OUT"
