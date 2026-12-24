#!/bin/bash
# **基盤記事 2 本（門前仲町・都心再開発）に載せた X 投稿 6 本が実在するかを、公式の oEmbed で確かめる（t1914・読むだけ・$0）。**
# 前回 t1901/t1902 の syndication は本文が空（@undefined）だった。oEmbed（publish.twitter.com）は投稿者名と本文の HTML を返す。
# ログインしない。返った本文と投稿者名・URL だけをレポートに書く。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1914"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-x-embed-oembed-verify-1224b.md"
mkdir -p "$RDIR"
{ echo "# X 投稿の実在確認（oEmbed・$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
for ID in 1860587859343999150 1972426821913485604 1978989543131840668 2023664263760675207 2046162699944616178 2125775407983305160; do
  URL="https://x.com/i/status/$ID"
  RES="$(curl -sSL --max-time 20 -w '\n__HTTP__%{http_code}' "https://publish.twitter.com/oembed?omit_script=1&url=$URL" 2>&1)"
  CODE="${RES##*__HTTP__}"
  BODY="${RES%$'\n'__HTTP__*}"
  echo "## $ID（HTTP $CODE）" >> "$OUT"
  if [ "$CODE" = "200" ]; then
    echo "$BODY" | /usr/bin/python3 -c "
import sys,json,re,html
d=json.load(sys.stdin)
t=re.sub(r'<[^>]+>',' ',d.get('html',''))
print('- 投稿者: **%s**（%s）'%(d.get('author_name'),d.get('author_url')))
print('- 本文: '+re.sub(r'\s+',' ',html.unescape(t))[:400])
" >> "$OUT" 2>&1
  else
    echo "- 取れなかった: $(echo "$BODY" | head -c 200)" >> "$OUT"
  fi
  echo >> "$OUT"
done
cat "$OUT"
exit 0
