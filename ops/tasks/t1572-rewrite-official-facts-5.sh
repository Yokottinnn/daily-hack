#!/bin/bash
# 比較記事リライト 2 回目: 薬価基準 12/4 適用リストのヘパリン類似物質ローションの行と、429 で取れなかったページを読み直す（t1572・読むだけ・LLM 不使用）。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1572-rewrite-official-facts-5.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# 薬価 12/4 リストと再取得（t1572）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1572-read.py"
cat > "$PYF" <<'PYEOF'
import re,time,io,zipfile,html,urllib.request,urllib.parse
H={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"}
def get(u,t=20):
    return urllib.request.urlopen(urllib.request.Request(u,headers=H),timeout=t).read(30000000)
def dec(raw):
    for e in ("utf-8","cp932"):
        try: return raw.decode(e)
        except Exception: pass
    return raw.decode("utf-8","ignore")
P="https://www.mhlw.go.jp/topics/2026/04/tp20260401-01.html"
print("## 薬価基準リストのページのリンク（xlsx・pdf・zip）")
try:
    b=dec(get(P))
    links=re.findall(r'<a[^>]+href="([^"]+\.(?:xlsx|xls|pdf|zip))"[^>]*>(.*?)</a>',b,re.S)
    for h,t in links[:40]:
        print("-",re.sub(r"\s+"," ",re.sub(r"<[^>]+>","",html.unescape(t))).strip()[:80],"|",h)
except Exception as e:
    links=[]; print("取得できず",type(e).__name__,e)
print()
def xlsx_rows(raw,pat):
    z=zipfile.ZipFile(io.BytesIO(raw))
    ss=[]
    if "xl/sharedStrings.xml" in z.namelist():
        x=z.read("xl/sharedStrings.xml").decode("utf-8","ignore")
        for si in re.findall(r"<si>(.*?)</si>",x,re.S):
            ss.append("".join(re.findall(r"<t[^>]*>(.*?)</t>",si,re.S)))
    n=0
    for name in z.namelist():
        if not name.startswith("xl/worksheets/sheet"): continue
        x=z.read(name).decode("utf-8","ignore")
        for row in re.findall(r"<row[ >].*?</row>",x,re.S):
            cells=[]
            for m in re.finditer(r'<c [^>]*?(?:t="(\w+)")?[^>]*>(?:<f>.*?</f>)?(?:<v>(.*?)</v>)?',row,re.S):
                t,v=m.group(1),m.group(2)
                if v is None: continue
                cells.append(ss[int(v)] if t=="s" and v.isdigit() and int(v)<len(ss) else v)
            s=" | ".join(cells)
            if re.search(pat,s):
                print("  ",s[:230]); n+=1
                if n>=25: return
for h,t in links:
    tt=re.sub(r"<[^>]+>","",html.unescape(t))
    if h.endswith(".xlsx") and ("外用" in tt or "薬価" in tt or "別添" in tt or "2" in tt):
        u=urllib.parse.urljoin(P,h)
        print("## 読む:",tt.strip()[:60],u)
        try:
            raw=get(u,40); xlsx_rows(raw,r"ヘパリン類似物質ローション|ヒルドイドローション")
        except Exception as e:
            print("  取得できず",type(e).__name__,e)
        print()
print("## 再取得（429 のページ）")
for u,pat in [("https://kenei-online.shop/products/healmild_lotion",r"円|在庫|送料"),
 ("https://store.ux-xu.com/products/qoobo",r"円|在庫|SOLD|売り切れ"),
 ("https://sun-s.work/products/eh32490-set",r"円|在庫|SOLD|売り切れ"),
 ("https://sun-s.work/products/rd9570",r"円|在庫|SOLD|売り切れ"),
 ("https://hagoogi.com/products/hand-warmer-ot-96h",r"円|在庫|SOLD|売り切れ"),
 ("https://francfranc.com/products/1109100032795",r"円|在庫|SOLD|売り切れ|完売")]:
    print("##",u)
    time.sleep(25)
    try:
        b=dec(get(u,15))
    except Exception as e:
        print("  取得できず",type(e).__name__,str(e)[:60]); continue
    b=re.sub(r"(?is)<(script|style|noscript)[^>]*>.*?</\1>"," ",b)
    b=re.sub(r"(?s)<[^>]+>","\n",b); b=html.unescape(b)
    seen=set(); n=0
    for l in b.split("\n"):
        l=re.sub(r"\s+"," ",l).strip()
        if 2<len(l)<120 and re.search(pat,l) and l not in seen:
            seen.add(l); print("-",l); n+=1
            if n>=14: break
    print()
PYEOF
"$PY" "$PYF" >> "$OUT" 2>&1
rm -f "$PYF"
cat "$OUT"
