#!/bin/bash
# x722（2026-12-14・$0）: 相互の解除ジョブ（mutual-prune.js）が 12/10 から「自分のハンドルが読めない」で何もしていない。原因は X の画面の変更で、ハンドルを読む AppTabBar_Profile_Link が無くなったこと（x721）。follow-balance は同じ時に SELF_HANDLE（既定 heng_ji31590）へ切り替える作りで動いていた（x395）。mutual-prune にも同じ切り替えを入れる。元は .bak-x722。構文が通ったときだけ書き換え、ジョブを 1 回起動する。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts/mutual-prune.js"; OUT="$RDIR/x722-mutual-prune-self-handle.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# mutual-prune の自分のハンドルの切り替え（$(date '+%F %T') JST）"; echo '```'
if grep -q "x722-self-handle" "$S"; then echo "もう入っている。変えない"
else
  cp "$S" "$S.bak-x722"
  "$NODE_BIN" -e '
const fs=require("fs");const [p,out]=process.argv.slice(1);let s=fs.readFileSync(p,"utf8");
const a=`if (!me) { log("**自分のハンドルが読めない。何もしない。**"); await page.close(); return; }`;
if(!s.includes(a)){console.log("置き換え先が見つからない。変えない");process.exit(1);}
const b=`if (!me) { me = process.env.SELF_HANDLE || "heng_ji31590"; log("自分のハンドルが画面から読めない → " + me + " を使う（x722-self-handle・follow-balance の x395 と同じ）"); }`;
fs.writeFileSync(out,s.replace(a,b));console.log("書き換え案を作った");' "$S" "$W/scripts/mutual-prune.chk.js" 2>&1
  if [ -f "$W/scripts/mutual-prune.chk.js" ] && "$NODE_BIN" --check "$W/scripts/mutual-prune.chk.js" 2>&1; then mv "$W/scripts/mutual-prune.chk.js" "$S"; echo "書き換えた。元は $S.bak-x722"; else rm -f "$W/scripts/mutual-prune.chk.js"; echo "構文が通らない。変えない"; fi
fi
grep -n "x722-self-handle" "$S" | head -2 | cut -c1-160
echo '```'; echo; echo "## ジョブを 1 回起動する"; echo '```'
LBL="$(launchctl print "gui/$(id -u)" 2>/dev/null | grep -o "ai.openclaw.mutual-prune\|com.dailyhack.mutual-prune" | head -1)"
echo "ラベル: ${LBL:-見つからない}"
[ -n "${LBL:-}" ] && { launchctl kickstart -k "gui/$(id -u)/$LBL" >/dev/null 2>&1; echo "起動した（結果は次のログで読む。起動時に最大の待ちがある）"; }
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
