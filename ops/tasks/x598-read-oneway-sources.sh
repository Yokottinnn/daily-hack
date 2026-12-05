#!/bin/bash
# x598（2026-12-05・読むだけ・$0）: 利用者「そもそも今フォローしてる人が間違っている。インフルエンサー・企業・スポーツチームのように、基本的にフォローバックしてくれない人を大量にフォローしている。以降そうならないようにそもそもしてください」。
# どのジョブが、フォローバックしない人（片思い）をフォローしてきたかを、followed.json（フォローの記録）と一覧から数える。何も書き換えない。ハンドルは出さない。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="${OPS_REPORT_DIR:-/tmp}/x598-read-oneway-sources.md"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{
echo "# 片思いをフォローしてきたジョブ（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
"$NODE_BIN" -e '
const fs=require("fs"),D=process.argv[1];
const L=JSON.parse(fs.readFileSync(D+"/follow-balance-lists.json","utf8"));
const fol=new Set((L.followers||[]).map(x=>String(x).toLowerCase()));
const fg=(L.following||[]).map(x=>String(x).toLowerCase());
const one=fg.filter(h=>!fol.has(h));
console.log("\n## 1. 一覧（"+L.at+"）\n```");
console.log("フォロー中の一覧 "+fg.length+" 件 ／ そのうち片思い（フォロワーに居ない）"+one.length+" 件");
const F=JSON.parse(fs.readFileSync(D+"/followed.json","utf8"));
const fm=F.followed||{};
const keys=Object.keys(fm);
console.log("followed.json の記録 "+keys.length+" 件 ／ 値の形（1 件・ハンドルは出さない）:");
const sample=fm[keys[0]];console.log(JSON.stringify(sample).replace(/@[A-Za-z0-9_]+/g,"@<伏せ>").slice(0,300));
console.log("```");
const get=(h)=>fm[h]||fm["@"+h]||null;
const src=(e)=>e?String(e.source||e.src||e.via||e.reason||e.job||e.kind||"(source なし)"):"(記録なし)";
const by={},byAll={};
for(const h of one){const k=src(get(h));by[k]=(by[k]||0)+1}
for(const h of fg){const k=src(get(h));byAll[k]=(byAll[k]||0)+1}
console.log("\n## 2. 片思いの内訳（記録の source ごと）\n```");
Object.entries(by).sort((a,b)=>b[1]-a[1]).slice(0,15).forEach(([k,v])=>console.log(String(v).padStart(4)+"  "+k+"  （一覧全体では "+(byAll[k]||0)+"）"));
console.log("```");
// 日ごと（直近 30 日）の、フォローした数と、そのうち今は片思いの数
const oneSet=new Set(one);const day={};
for(const [h,e] of Object.entries(fm)){const t=e&&(e.at||e.ts||e.followed_at);if(!t)continue;const d=String(t).slice(0,10);if(d<"2026-11-05")continue;const k=h.replace(/^@/,"").toLowerCase();day[d]=day[d]||{n:0,one:0};day[d].n++;if(oneSet.has(k))day[d].one++}
console.log("\n## 3. 日ごと（11/5 以降）: フォローした数 ／ そのうち今は片思い\n```");
Object.keys(day).sort().forEach(d=>console.log(d+"  "+String(day[d].n).padStart(3)+" ／ "+String(day[d].one).padStart(3)));
console.log("```");
' "$D" 2>&1
echo; echo "## 4. フォローを押すスクリプト（名前だけ）"; echo '```'
grep -lE 'unfollow|-follow"|follow-btn|testid.*follow' "$W"/scripts/*.js 2>/dev/null | sed "s#$W/scripts/##" | head -30
echo '```'
echo; echo "## 5. 各ジョブの 1 回あたりの上限・起動回数（plist の環境変数と起動時刻）"; echo '```'
for lb in competitor-follower-follow hashtag-follow badge-followback reply-followback-check x-follower-follow follow-daily follow-morning; do
  P="$HOME/Library/LaunchAgents/ai.openclaw.$lb.plist"; [ -f "$P" ] || P="$(ls "$HOME"/Library/LaunchAgents/*"$lb"*.plist 2>/dev/null | head -1)"
  [ -f "$P" ] || { echo "[$lb] plist なし"; continue; }
  echo "[$lb] $(plutil -p "$P" 2>/dev/null | grep -E 'Hour|Minute|MAX|LIMIT|PER_RUN|TOP|MIN_' | tr -s ' \n' ' ' | cut -c1-300)"
done
echo '```'
} 2>&1 | perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g' > "$OUT"
head -c 300 "$OUT"; exit 0
