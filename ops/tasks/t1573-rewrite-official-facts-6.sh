#!/bin/bash
# 比較記事リライト 2 回目: 薬価基準 12/4 適用リストのヘパリン類似物質ローションの行と、429 で取れなかったページを読み直す（t1573・読むだけ・LLM 不使用）。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1573-rewrite-official-facts-5.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# 薬価 12/4 リストの外用薬（t1573）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1573-read.py"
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
for h in ["/topics/2026/04/xls/tp20261204-01_01.xlsx","/topics/2026/04/xls/tp20261204-01_02.xlsx","/topics/2026/04/xls/tp20261204-01_03.xlsx","/topics/2026/04/xls/tp20261204-01_05.xlsx","/topics/2026/04/xls/tp20260401-01_04.xlsx","/topics/2026/04/xls/tp20260401-01_05.xlsx","/topics/2026/04/xls/tp20260401-01_06.xlsx"]:
    u=urllib.parse.urljoin(P,h)
    print("## 読む:",u)
    try:
        raw=get(u,40); xlsx_rows(raw,r"ヘパリン類似物質ローション|ヒルドイドローション")
    except Exception as e:
        print("  取得できず",type(e).__name__,e)
    print()
PYEOF
"$PY" "$PYF" >> "$OUT" 2>&1
rm -f "$PYF"
cat "$OUT"
