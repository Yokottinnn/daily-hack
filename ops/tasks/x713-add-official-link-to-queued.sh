#!/bin/bash
# x713（2026-12-13・$0）: 予約済みの 2 本（有明ガーデンの手作りイベント 12/14・無料シャトルバス 12/17）の「2 本目の投稿」に、公式ページのリンクを 1 行足す。
# 利用者（2026-12-13）がダイアログで「手作りイベント（12/14）に足す」「無料シャトルバス（12/17）に足す」を選んだ。1 本目の文面は変えない。
# キューの該当エントリの thread_chain[1].text を、main の posts.json の [2/2]（公式リンク入り）に差し替えるだけ。予約のジョブはそのまま（出す時にキューを読む）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
OUT="${OPS_REPORT_DIR:-/tmp}/x713-add-official-link.md"
{
echo "# 予約済み 2 本に公式リンクを足す（$(date '+%F %T') JST・\$0）"; echo '```'
git -C "$REPO" fetch -q origin main 2>/dev/null || true
node -e '
const fs=require("fs"),{execFileSync}=require("child_process");
const [qp,repo]=process.argv.slice(1);
const show=p=>execFileSync("git",["-C",repo,"show","origin/main:"+p],{encoding:"utf8",maxBuffer:16*1024*1024});
const P=JSON.parse(show("scripts/image-review/posts.json"));
const w=s=>{let n=0;for(const c of s.replace(/https?:\/\/\S+/g,"#".repeat(23)))n+=c.codePointAt(0)<0x80?1:2;return n};
const targets=[["x-news-20261214-ariake-xmas-ws","news-ariake-xmas-ws","https://ariake.shopping-sumitomo-rd.com/event/"],["x-news-20261217-teamlab-shuttle","news-teamlab-shuttle-1211","https://ariake.shopping-sumitomo-rd.com/facility_notice/5759/"]];
const q=JSON.parse(fs.readFileSync(qp,"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);
if(!Array.isArray(rows)){console.log("FAIL キューの配列が取れない");process.exit(1);}
let ok=0;
for(const [id,key,url] of targets){
  const e=rows.find(r=>r&&r.id===id);
  if(!e){console.log("  "+id+": キューに無い（足さない）");continue;}
  if(e.status==="posted"){console.log("  "+id+": もう出ている（足さない）");continue;}
  const t=P[key];
  if(!t||t.length!==2||!t[1].includes(url)){console.log("  "+id+": main の文面に公式リンクが無い（足さない）");continue;}
  if(w(t[1])>275){console.log("  "+id+": [2/2] が重み 275 超（足さない）");continue;}
  if(!e.thread_chain||!e.thread_chain[1]){console.log("  "+id+": thread_chain[1] が無い（足さない）");continue;}
  if(e.thread_chain[0].text!==t[0]){console.log("  "+id+": 1 本目の文面が main と違う。足さずに止める（承認済みの版を勝手に変えない）");continue;}
  const before=e.thread_chain[1].text;e.thread_chain[1].text=t[1];
  console.log("  "+id+": 2 本目を差し替えた（重み "+w(t[1])+"／前 "+w(before)+"）status="+e.status+" scheduled_at="+e.scheduled_at);ok++;
}
fs.writeFileSync(qp+".tmp",JSON.stringify(q,null,2));fs.renameSync(qp+".tmp",qp);JSON.parse(fs.readFileSync(qp,"utf8"));
console.log("対象 2 / 足した "+ok);
' "$D/post_queue.json" "$REPO" 2>&1
echo '```'
echo; echo "## 予約のジョブが載っているか"; echo '```'
for L in com.dailyhack.publish-ariake-xmas-ws-oneshot com.dailyhack.publish-teamlab-shuttle-oneshot; do
  if launchctl print "gui/$(id -u)/$L" >/dev/null 2>&1; then echo "  $L → 載っている"; else echo "  $L → **載っていない**"; fi; done
echo '```'
echo; echo "**読み取りと書き換えだけ（\$0／回・\$0／日・\$0／月）。**"
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
