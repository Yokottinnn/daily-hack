#!/bin/bash
# 比較記事（オイルヒーターの電気代・足元パネルヒーター）用: 公式ページの仕様の行を読むだけ（t1580・読むだけ・買わない・LLM 不使用）。
# クラウドからは Iris Ohyama が 403 を返すため Mac に取らせる。ログインが要るページは読まない。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1580-heater-official-specs.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# 暖房機の公式仕様（t1580）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1580-read.py"
cat > "$PYF" <<'PYEOF'
import re,urllib.request,html,subprocess,os,tempfile,concurrent.futures as cf
URLS="""https://www.irisohyama.co.jp/products/electrical-appliances/seasonal-appliances/oil-heater/straight-fin/oil-heater-straight-bets-fin
https://www.irisohyama.co.jp/products/electrical-appliances/seasonal-appliances/oil-heater/wave-fin/wave-type-oil-heater
https://www.irisohyama.co.jp/products/electrical-appliances/seasonal-appliances/oil-heater/24h-with-on-off-timer/wave-type-oil-heater-24h-with-on-off-timer
https://www.irisohyama.co.jp/products/electrical-appliances/seasonal-appliances/oil-heater/mini/mini-oil-heater
https://www.irisohyama.co.jp/products/electrical-appliances/seasonal-appliances/
https://www.irisohyama.co.jp/products/manual/pdf/568915.pdf
https://www.irisohyama.co.jp/products/manual/pdf/562061.pdf
https://book.yamazen.co.jp/product/detail/I00003602
https://book.yamazen.co.jp/downloads/W7N272PDO-L124/
https://panasonic.jp/danbo/products/DC-PKD4/spec.html
https://panasonic.jp/danbo/p-db/DC-PKD4.html
https://book.yamazen.co.jp/product/detail/I00004157
https://book.yamazen.co.jp/product/detail/I00008536
https://www.teknos.co.jp/""".split()
PAT=re.compile(r"W|円|畳|㎡|m²|質量|kg|cm|mm|℃|度|サイズ|寸法|タイマー|サーモ|センサー|転倒|過熱|ヒューズ|型番|品番|コード|電気代|電力|運転|暖房|発売|方式|パネル|ヒーター")
H={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"}
def pdftext(b):
    d=tempfile.mkdtemp(); p=os.path.join(d,"a.pdf"); open(p,"wb").write(b)
    sw=os.path.join(d,"a.swift")
    open(sw,"w").write('import PDFKit\nlet d=PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1]))!\nprint(d.string ?? "")\n')
    try:
        r=subprocess.run(["swift",sw,p],capture_output=True,text=True,timeout=120)
        return r.stdout
    except Exception as e:
        return "PDF 読めず: %s"%e
def get(u):
    out=[]
    try:
        r=urllib.request.urlopen(urllib.request.Request(u,headers=H),timeout=20)
        code=r.status; raw=r.read(6000000)
    except Exception as e:
        return u,["取得できず: %s %s"%(type(e).__name__,str(e)[:80])]
    if u.endswith(".pdf") or raw[:4]==b"%PDF":
        b=pdftext(raw); out.append("HTTP %s / PDF"%code)
    else:
        b=raw.decode("utf-8","ignore")
        m=re.search(r"(?is)<title[^>]*>(.*?)</title>",b)
        out.append("HTTP %s / title: %s"%(code,re.sub(r"\s+"," ",html.unescape(m.group(1))).strip()[:100] if m else "-"))
        b=re.sub(r"(?is)<(script|style|noscript)[^>]*>.*?</\1>"," ",b)
        b=re.sub(r"(?s)<[^>]+>","\n",b); b=html.unescape(b)
        if "seasonal-appliances/" in u and u.endswith("appliances/"):
            for l in sorted(set(re.findall(r'href="([^"]*(?:panel|heater|desk)[^"]*)"',raw.decode("utf-8","ignore")))): out.append("LINK "+l)
    seen=set()
    for l in b.split("\n"):
        l=re.sub(r"\s+"," ",l).strip()
        if 2<len(l)<160 and PAT.search(l) and l not in seen:
            seen.add(l); out.append(l)
            if len(out)>=90: break
    return u,out
with cf.ThreadPoolExecutor(4) as ex:
    for u,out in ex.map(get,URLS):
        print("## "+u)
        for l in out: print("- "+l)
        print()
PYEOF
"$PY" "$PYF" >> "$OUT" 2>&1
rm -f "$PYF"
cat "$OUT"
