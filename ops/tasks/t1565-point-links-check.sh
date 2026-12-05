#!/bin/bash
# ポイント記事の公式リンク 5 社の確認（読むだけ・LLM 不使用）。応答・最終 URL・title だけを出す。本文は保存しない。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1565-point-links-check.md"
mkdir -p "$RDIR"
PY=/opt/homebrew/bin/python3; [ -x "$PY" ] || PY="$(command -v python3 || true)"
{ echo "# ポイント記事の公式リンク確認（t1565）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
[ -n "$PY" ] || { echo "python3 が無い" >> "$OUT"; cat "$OUT"; exit 0; }
PYF="$RDIR/.t1565-read.py"
cat > "$PYF" <<'PYEOF'
import sys,re,urllib.request,html
u=sys.argv[1]
req=urllib.request.Request(u,headers={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"})
try:
    r=urllib.request.urlopen(req,timeout=25)
    b=r.read(400000).decode("utf-8","ignore")
    t=re.search(r"(?is)<title[^>]*>(.*?)</title>",b)
    print("status:",r.status); print("final:",r.geturl())
    print("title:",re.sub(r"\s+"," ",html.unescape(t.group(1))).strip()[:150] if t else "(なし)")
except Exception as e:
    print("取得できず:",type(e).__name__,str(e)[:150])
PYEOF
for u in https://dpoint.docomo.ne.jp/ https://www.ponta.jp/ https://www.waon.net/ https://www.nanaco-net.jp/ https://trima.jp/; do
  echo "## $u" >> "$OUT"
  "$PY" "$PYF" "$u" >> "$OUT" 2>&1
  echo >> "$OUT"
done
cat "$OUT"
