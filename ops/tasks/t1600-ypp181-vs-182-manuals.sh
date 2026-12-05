#!/bin/bash
# 山善 YPP-181HK と YPP-182HK の公式取扱説明書（PDF）と商品ページの仕様の行を読み比べる（t1600・読むだけ・LLM 不使用）。
# クラウドには日本語フォントが無く PDF の本文が読めないため、Mac の PDFKit に読ませる。ログインが要るページは読まない。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1600-ypp181-vs-182-manuals.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# YPP-181HK と YPP-182HK の公式資料（t1600）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1600-read.py"
cat > "$PYF" <<'PYEOF'
import re,urllib.request,html,subprocess,os,tempfile
URLS="""https://book.yamazen.co.jp/downloads/W7N1991PYPP-181HK/?mode=view
https://book.yamazen.co.jp/downloads/W7N3188PYPP-182HK/?mode=view
https://book.yamazen.co.jp/support/manual_search/?keyword=YPP-181HK
https://book.yamazen.co.jp/product/detail/I00008536""".split()
H={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"}
def pdftext(b):
    d=tempfile.mkdtemp(); p=os.path.join(d,"a.pdf"); open(p,"wb").write(b)
    sw=os.path.join(d,"a.swift")
    open(sw,"w").write('import PDFKit\nlet d=PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1]))!\nprint(d.string ?? "")\n')
    try:
        return subprocess.run(["swift",sw,p],capture_output=True,text=True,timeout=120).stdout
    except Exception as e:
        return "PDF 読めず: %s"%e
for u in URLS:
    print("## "+u)
    try:
        r=urllib.request.urlopen(urllib.request.Request(u,headers=H),timeout=25); raw=r.read(6000000)
    except Exception as e:
        print("- 取得できず: %s %s\n"%(type(e).__name__,str(e)[:80])); continue
    if raw[:4]==b"%PDF":
        print("- PDF %d bytes"%len(raw)); b=pdftext(raw)
        for l in b.split("\n"):
            l=re.sub(r"\s+"," ",l).strip()
            if l: print("- "+l[:200])   # 取扱説明書は短い（4 ページ）ので全行出す
    else:
        b=raw.decode("utf-8","ignore")
        b=re.sub(r"(?is)<(script|style|noscript)[^>]*>.*?</\1>"," ",b)
        b=html.unescape(re.sub(r"(?s)<[^>]+>","\n",b))
        seen=set()
        for l in b.split("\n"):
            l=re.sub(r"\s+"," ",l).strip()
            if re.search(r"YPP|型番|仕様|消費|電気代|表面温度|サイズ|重さ|保証|Wh|コード",l) and l not in seen and len(l)<160:
                seen.add(l); print("- "+l)
    print()
PYEOF
"$PY" "$PYF" >> "$OUT" 2>&1
rm -f "$PYF"
cat "$OUT"
