#!/bin/bash
# x626（2026-12-07）: フォロー・コメントが日ごとに何件動き、なぜ想定（フォロー 1 日約 20・コメント 1 日 10 前後）に届かないかを、各ジョブのログから日別に数える（読むだけ・費用 $0・LLM 不使用）。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x626-read-daily-actions-detail.md"
{
echo "# フォロー・コメントの日別の内訳（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## ① ジョブごとの「成功（✅/follow ok）」と「失敗（exec err・paced・skip）」の件数（日付は UTC の行の日付・直近 10 日）"
"$NODE_BIN" -e '
const fs=require("fs"),p=require("path");const L=process.argv[1];
const jobs={"competitor-follower-follow":{ok:/✅/,err:/exec err|❌/,skip:/skip|SKIP/},"hashtag-follow":{ok:/✅|followed/i,err:/exec err|❌/,skip:/skip|SKIP|paced/i},"badge-followback":{ok:/✅|followed|follow ok/i,err:/exec err|❌|error/i,skip:/skip|paced/i},"incoming-reply-watcher":{ok:/👤 follow (ok|done)|follow ✅|followed/i,err:/follow exec err/,skip:/follow skip/},"comment-warmup":{ok:/follow @[^ ]+: (✅|ok|followed)/i,err:/follow @[^ ]+: (❌|err)/i,skip:/follow @[^ ]+: skip/i}};
const days=[];for(let i=9;i>=0;i--)days.push(new Date(Date.now()-i*864e5).toISOString().slice(0,10));
for(const [j,re] of Object.entries(jobs)){
  let txt="";try{txt=fs.readFileSync(p.join(L,j+".log"),"utf8")}catch{console.log("### "+j+"  ログ無し");continue}
  const lines=txt.split("\n").filter(l=>/^\[?20\d\d-\d\d-\d\d/.test(l));
  console.log("### "+j);
  for(const d of days){const ls=lines.filter(l=>l.replace(/^\[/,"").startsWith(d));if(!ls.length){console.log("  "+d+"  行なし");continue}
    const c=(r)=>ls.filter(l=>r.test(l)).length;console.log("  "+d+"  成功 "+c(re.ok)+" ／ 失敗 "+c(re.err)+" ／ 見送り "+c(re.skip)+"（行 "+ls.length+"）")}
}' "$L" 2>&1
echo; echo "## ② コメント: 日別の「N drafts」（comment-warmup の orchestrator done）と、作れなかった理由の分類"
"$NODE_BIN" -e '
const fs=require("fs");const t=fs.readFileSync(process.argv[1]+"/comment-warmup.log","utf8").split("\n");
const by={};const why={};
for(const l of t){const m=l.match(/^\[(\d{4}-\d{2}-\d{2})T[^\]]*\] === orchestrator done: (\d+) drafts/);if(m)by[m[1]]=(by[m[1]]||0)+Number(m[2]);
 const g=l.match(/^\[(\d{4}-\d{2}-\d{2})T[^\]]*\] gen failed .*?"error":"([^"]{0,28})/);if(g){const k=g[1]+" "+g[2].replace(/[0-9]+/g,"N");why[k]=(why[k]||0)+1}
 const c=l.match(/^\[(\d{4}-\d{2}-\d{2})T[^\]]*\].*(credit|billing|balance|invalid x-api-key|401|429|overloaded)/i);if(c){const k=c[1]+" API: "+c[2].toLowerCase();why[k]=(why[k]||0)+1}}
console.log("[日別 drafts]");for(const d of Object.keys(by).sort().slice(-20))console.log("  "+d+"  "+by[d]);
console.log("[作れなかった理由（日付つき上位）]");Object.entries(why).sort().slice(-30).forEach(([k,v])=>console.log("  "+k+"  "+v));' "$L" 2>&1
echo; echo "## ③ 今日（直近 24 時間）のフォローを止めた理由（follow-handle の step 別）"
for F in competitor-follower-follow hashtag-follow comment-warmup incoming-reply-watcher; do
  echo "[$F] step の件数（直近 24 時間の行のみ）"
  grep -a '"step"' "$L/$F.log" 2>/dev/null | tail -300 | grep -aoE '"step":"[a-z-]+"' | sort | uniq -c | sort -rn | head -6 | sed 's/^/    /'
done
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
