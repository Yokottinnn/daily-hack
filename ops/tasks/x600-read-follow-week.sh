#!/bin/bash
# x600（2026-12-06）: 直近 1 週間のフォロー・アンフォローの実数を日ごとに読む（読むだけ・費用 $0・LLM 不使用）。
# 数の出どころ: ① following-snapshots / follower-snapshots（毎日の実数の記録）② followed.json（こちらから押した日時）③ 解除のログ（follow-balance・mutual-prune）。ハンドルは出さない。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; L="$W/logs"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x600-read-follow-week.md"
{
echo "# フォロー・アンフォローの 1 週間（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## ① 毎日の実数の記録（フォロー中 / フォロワー）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs"),p=require("path");
const cnt=(f)=>{try{const j=JSON.parse(fs.readFileSync(f,"utf8"));const a=Array.isArray(j)?j:(j.following||j.followers||j.handles||Object.keys(j));return Array.isArray(a)?a.length:null}catch{return null}};
for(const [name,dir] of [["フォロー中",process.argv[1]+"/following-snapshots"],["フォロワー",process.argv[1]+"/follower-snapshots"]]){
  let fs2=[];try{fs2=fs.readdirSync(dir).filter(f=>/^\d{4}-\d{2}-\d{2}/.test(f)).sort().slice(-9)}catch{}
  console.log("--- "+name);for(const f of fs2)console.log("  "+f.slice(0,10)+"  "+cnt(p.join(dir,f)));
}' "$D" 2>&1
echo '```'
echo; echo "## ② こちらから押した件数（followed.json の日付別・直近 8 日）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const j=JSON.parse(fs.readFileSync(process.argv[1]+"/followed.json","utf8"));
const m=j.followed||j;const by={};
const jst=(t)=>new Date(new Date(t).getTime()+9*3600e3).toISOString().slice(0,10);
for(const v of Object.values(m)){const t=(v&&(v.at||v.ts||v.followed_at))||null;if(!t)continue;const d=jst(t);by[d]=(by[d]||0)+1}
for(const d of Object.keys(by).sort().slice(-8))console.log("  "+d+"  "+by[d]+" 件");' "$D" 2>&1
echo '```'
echo; echo "## ③ 解除のログ（日付別の「外した」件数）"; echo '```'
echo "[follow-balance] 各回の最後の行（外した: N 件）を日付ごとに合算"
grep -h '=== 外した:' "$L/follow-balance.log" 2>/dev/null | sed -E 's/^\[([0-9-]{10})T[^]]*\].*外した: ([0-9]+) 件.*/\1 \2/' | awk '{a[$1]=$2; } END{}{}' >/dev/null
grep -h '=== 外した:' "$L/follow-balance.log" 2>/dev/null | sort -u | sed -E 's/^\[([0-9-]{10})T[^]]*\].*外した: ([0-9]+) 件.*/\1 \2/' | awk '{s[$1]+=$2} END{for(d in s)print "  "d"  "s[d]" 件"}' | sort | tail -9
echo "[mutual-prune] 件数が読める行（最後の 12 行）"
grep -hE '外した|unfollow|解除' "$L/mutual-prune.log" 2>/dev/null | grep -E '^\[?20[0-9]{2}-' | cut -c1-120 | tail -12 | sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g'
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
