#!/bin/bash
# x735（2026-12-16・$0）: 受け取った返信への自動返信（incoming-reply-watcher）が、自分の記事に根拠の無い事実を足した（12/15「愛知だけじゃなく三重もファミマ多め」）。利用者がダイアログで「根拠の無い一言を抑えるよう直す」を選んだ。プロンプトの【避ける】に「確かめられない事実を足さない」を足し、価値追加型は自分の投稿に書いてある事実だけにする。元は .bak-x735。構文が通ったときだけ書き換える。ジョブは動かしたまま（次の周回から効く）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts/incoming-reply-watcher.js"; OUT="$RDIR/x735-patch-no-unverified.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 根拠の無い一言を抑える修正（$(date '+%F %T') JST）"; echo '```'
if grep -q "x735-no-unverified" "$S"; then echo "もう入っている。変えない"
else
  cp "$S" "$S.bak-x735"
  "$NODE_BIN" -e '
const fs=require("fs");const [p,out]=process.argv.slice(1);let s=fs.readFileSync(p,"utf8");
const a="【避ける】";
if(!s.includes(a)){console.log("置き換え先が見つからない。変えない");process.exit(1);}
s=s.replace(a,"【避ける】\n- x735-no-unverified: 自分の投稿に書いていない事実（地域・数字・店・商品の情報）を足さない。確かめられないことは書かない\n- 価値追加型は、自分の投稿に書いてある事実だけを足す。足せる事実が無ければ共感型・反応型にする");
fs.writeFileSync(out,s);console.log("書き換え案を作った");' "$S" "$W/scripts/incoming-reply-watcher.chk.js" 2>&1
  if [ -f "$W/scripts/incoming-reply-watcher.chk.js" ] && "$NODE_BIN" --check "$W/scripts/incoming-reply-watcher.chk.js" 2>&1; then mv "$W/scripts/incoming-reply-watcher.chk.js" "$S"; echo "書き換えた。元は $S.bak-x735"; else rm -f "$W/scripts/incoming-reply-watcher.chk.js"; echo "構文が通らない／置き換えに失敗。変えない"; fi
fi
grep -n "x735-no-unverified\|x733-no-follow\|x732-no-ads" "$S" | cut -c1-100 | head -5
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
