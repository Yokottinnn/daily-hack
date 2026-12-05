#!/bin/bash
# x585（2026-12-05・読むだけ・$0）: 利用者が「フォロー解除が効かない原因を直す」を選んだ。follow-balance.js が解除の候補に『実はフォローしていない人』を混ぜる原因を、コードの該当部分で読む。何も書き換えない。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; F="$W/scripts/follow-balance.js"
OUT="${OPS_REPORT_DIR:-/tmp}/x585-follow-balance-code.md"
hide() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g'; }
{
echo "# follow-balance.js の候補の作り方（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 行数と更新日時"; echo '```'; wc -l "$F"; ls -la "$F" | sed "s#$HOME#~#"; echo '```'
echo; echo "## 『一覧の取り込み間違い』の前後（番号つき）"; echo '```'
n="$(grep -n '一覧の取り込み間違い' "$F" | head -1 | cut -d: -f1)"
if [ -n "$n" ]; then s=$((n-70)); [ "$s" -lt 1 ] && s=1; awk -v s="$s" -v e="$((n+25))" 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F" | cut -c1-240; else echo "見つからない"; fi
echo '```'
echo; echo "## 一覧（following / followers）を集める部分"; echo '```'
for pat in 'collectList\|async function collect\|MODE === "collect"\|/following' ; do grep -n "$pat" "$F" | head -12 | cut -c1-200; done
echo '```'
echo; echo "## 集める関数の本体（最初に出た function collect* から 60 行）"; echo '```'
m="$(grep -n 'function.*[Cc]ollect\|const collect' "$F" | head -1 | cut -d: -f1)"
[ -n "$m" ] && awk -v s="$m" -v e="$((m+60))" 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F" | cut -c1-240 || echo "見つからない"
echo '```'
echo; echo "## 一覧のキャッシュの形（件数だけ・名前は出さない）"; echo '```'
node -e '
const j=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));
console.log("at",j.at,"me",typeof j.me==="string"?"（名前あり）":typeof j.me);
for(const k of ["following","followers"]){const a=j[k];console.log(k,Array.isArray(a)?a.length+" 件（配列）":typeof a);}
const f=j.following||[];const fo=new Set((j.followers||[]).map(x=>String(x).toLowerCase()));
console.log("following のうち followers にも居る数:",f.filter(x=>fo.has(String(x).toLowerCase())).length);
const nf=JSON.parse(require("fs").readFileSync(process.argv[2],"utf8"));
console.log("notfollowing 件数:",Array.isArray(nf)?nf.length:Object.keys(nf).length);
const fl=new Set(f.map(x=>String(x).toLowerCase()));
const keys=Array.isArray(nf)?nf.map(x=>String(x.h||x.handle||x)):Object.keys(nf);
console.log("notfollowing のうち following 一覧に居る数:",keys.filter(k=>fl.has(k.toLowerCase())).length);
' "$W/data/follow-balance-lists.json" "$W/data/follow-balance-notfollowing.json" 2>&1 | head -12
echo '```'
} > "$OUT" 2>&1
hide < "$OUT" > "$OUT.tmp" && mv "$OUT.tmp" "$OUT"
head -c 300 "$OUT"; exit 0
