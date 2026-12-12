#!/bin/bash
# x673（2026-12-06）: 日々のフォロー・アンフォロー・他人の投稿へのコメントが、実際に毎日何件ずつ動いたかを一次情報から読む（読むだけ・費用 $0・LLM 不使用）。
# 一次情報: ① followed.json（こちらから押した日時）② 解除のログ（follow-balance・mutual-prune）③ post_queue.json（コメント＝id が comment- の posted と x_tweet_id）④ 台帳（直近 24 時間）⑤ ジョブの状態。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; L="$W/logs"; LA="$HOME/Library/LaunchAgents"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x673-read-daily-actions.md"
{
echo "# 日々のフォロー・アンフォロー・コメント（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## ① こちらから押したフォロー（followed.json・日別・直近 14 日）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const j=JSON.parse(fs.readFileSync(process.argv[1]+"/followed.json","utf8"));
const m=j.followed||j;const by={},src={};
const jst=(t)=>new Date(new Date(t).getTime()+9*3600e3).toISOString().slice(0,10);
for(const v of Object.values(m)){const t=(v&&(v.at||v.ts||v.followed_at))||null;if(!t)continue;const d=jst(t);by[d]=(by[d]||0)+1;const s=(v&&(v.source||v.via||v.route||v.from))||"不明";(src[d]=src[d]||{})[s]=(src[d][s]||0)+1}
for(const d of Object.keys(by).sort().slice(-14))console.log("  "+d+"  "+by[d]+" 件  "+JSON.stringify(src[d]));' "$D" 2>&1
echo '```'
echo; echo "## ② 解除（日別の「外した」件数）"; echo '```'
echo "[follow-balance]"
grep -h '=== 外した:' "$L/follow-balance.log" 2>/dev/null | sort -u | sed -E 's/^\[([0-9-]{10})T[^]]*\].*外した: ([0-9]+) 件.*/\1 \2/' | awk '{s[$1]+=$2} END{for(d in s)print "  "d"  "s[d]" 件"}' | sort | tail -14
echo "[mutual-prune]"
grep -h 'mutual-prune done:' "$L/mutual-prune.log" 2>/dev/null | sed -E 's/^\[([0-9-]{10})T[^]]*\].*done: ([0-9]+) 件.*/\1 \2/' | awk '{s[$1]+=$2} END{for(d in s)print "  "d"  "s[d]" 件"}' | sort | tail -14
echo '```'
echo; echo "## ③ コメント（post_queue.json で posted になった日別・id の種類別・直近 14 日）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const q=JSON.parse(fs.readFileSync(process.argv[1]+"/post_queue.json","utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);
const jst=(t)=>new Date(new Date(t).getTime()+9*3600e3).toISOString().slice(0,10);
const by={};let noTid=0;
for(const r of rows){if(!r||r.status!=="posted")continue;const t=r.posted_at||r.created_at;if(!t)continue;const kind=String(r.id||"").replace(/[-_]?\d.*$/,"")||"id不明";const d=jst(t);const k=(r.x_tweet_id?"":"[x_tweet_id無し]")+kind;by[d]=by[d]||{};by[d][k]=(by[d][k]||0)+1}
for(const d of Object.keys(by).sort().slice(-14))console.log("  "+d+"  "+JSON.stringify(by[d]));' "$D" 2>&1
echo '```'
echo; echo "## ④ 台帳（x-action-ledger・種類別・直近 24 時間の件数と最後の時刻）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const j=JSON.parse(fs.readFileSync(process.argv[1]+"/x-action-ledger.json","utf8"));const now=Date.now();
for(const [k,v] of Object.entries(j)){const a=(Array.isArray(v)?v:[]).filter(t=>now-t<24*3600e3);const last=a.length?new Date(a[a.length-1]+9*3600e3).toISOString().slice(5,16).replace("T"," "):"-";console.log("  "+k+"  24h "+a.length+" 件  最後 "+last+" JST")}' "$D" 2>&1
echo '```'
echo; echo "## ⑤ ジョブの状態（follow・comment・prune・reply を含むもの）"; echo '```'
for P in $(ls "$LA" 2>/dev/null | grep -Ei 'follow|comment|prune|reply|unfollow' | grep -v disabled); do
  LAB="${P%.plist}"
  S="$(launchctl print "gui/$(id -u)/$LAB" 2>/dev/null | grep -E '^\s+(state|runs|last exit code) ' | tr -s ' \t' ' ' | tr '\n' ';')"
  echo "  $LAB  ${S:-**載っていない**}"
done
echo '```'
echo; echo "## ⑥ 各ログの最終更新と直近の異常行"; echo '```'
for F in follow-handle follow-balance mutual-prune comment-warmup follow-from-replies incoming-reply-watcher; do
  [ -f "$L/$F.log" ] || continue
  echo "  [$F] 最終更新 $(stat -f '%Sm' -t '%m-%d %H:%M' "$L/$F.log" 2>/dev/null)  行数 $(wc -l < "$L/$F.log" | tr -d ' ')"
  grep -aiE 'error|fail|paced|skip|見送|止め' "$L/$F.log" 2>/dev/null | tail -3 | cut -c1-150 | sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g; s/^/      /'
done
echo '```'
echo; echo "## ⑦ ヘッダーの実数（直近のスナップショット）"; echo '```'
for X in following-snapshots follower-snapshots; do ls "$D/$X" 2>/dev/null | tail -3 | sed "s/^/  $X  /"; done
echo '```'
echo; echo "## ⑧ 返信系のキュー（最後の成功と最近の失敗）"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const q=JSON.parse(fs.readFileSync(process.argv[1]+"/post_queue.json","utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);
const c=rows.filter(e=>e&&/^comment-|^reply-/.test(String(e.id)));const ok=c.filter(e=>e.status==="posted"&&e.x_tweet_id).sort((a,b)=>String(b.posted_at||"").localeCompare(String(a.posted_at||"")));
console.log("返信系 "+c.length+" 件 / 投稿済み "+ok.length+" 件");ok.slice(0,4).forEach(e=>console.log("  成功",e.id,e.posted_at));
c.filter(e=>e.last_result&&e.last_result.ok===false).slice(-5).forEach(e=>console.log("  NG",e.id,JSON.stringify(e.last_result).slice(0,170)));' "$D" 2>&1
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
