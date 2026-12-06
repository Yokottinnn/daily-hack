#!/bin/bash
# x604（2026-12-06）: competitor-follower-follow が「exec err」で押せていない理由と、hashtag-follow の候補が 0 件の理由を読む。読むだけ・費用 $0・LLM 不使用。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"; S="$W/scripts"
OUT="${OPS_REPORT_DIR:-/tmp}/x604-read-follow-exec-err.md"
hide() { sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | cut -c1-240; }
{
echo "# フォローが押せていない理由（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## 1. competitor-follower-follow.log の日ごと（✅ と ❌ exec err）"; echo '```'
grep -E '^\[20' "$L/competitor-follower-follow.log" 2>/dev/null | awk '{d=substr($1,2,10); if($0~/✅/)ok[d]++; else if($0~/exec err/)er[d]++; else if($0~/=== end/)e[d]=e[d]" "$0} END{for(d in ok)seen[d]=1;for(d in er)seen[d]=1;for(d in seen)printf "%s ✅%d ❌%d\n",d,ok[d],er[d]}' | sort | tail -14
echo '```'
echo; echo "## 2. 「exec err」を出している行（競合スクリプト）"; echo '```'
grep -nE 'exec err|execFile|spawnSync|execSync|follow-handle' "$S/competitor-follower-follow.js" | cut -c1-240 | head -16
echo '```'
echo; echo "## 3. follow-handle.js の先頭（間隔の決まりを通す行・押さずに終わるときの出し方）"; echo '```'
sed -n 2p "$S/follow-handle.js" | cut -c1-900
echo '```'
echo; echo "## 4. 間隔の決まり（x-action-pacer.cjs）の『空かない』ときの返し方"; echo '```'
grep -nE 'process\.exit|until|wait|JST|0〜7|深夜|night|quiet|分|reason|ok:' "$W/lib/x-action-pacer.cjs" | cut -c1-200 | head -40
echo '```'
echo; echo "## 5. 競合フォロワー経由の直近の実行（開始〜終了の行）"; echo '```'
grep -E 'start:|=== end|SKIP|scrape|candidates|already|picks' "$L/competitor-follower-follow.log" | tail -16 | hide
echo '```'
echo; echo "## 6. hashtag-follow の候補が 0 件の理由（trend-detect の出力）"; echo '```'
grep -nE 'trend-detect|spawnSync|execSync|candidates|authors' "$S/hashtag-follow.js" | cut -c1-220 | head -14
ls "$S" | grep -i trend | head -5
grep -E 'trend|candidates|authors|parse' "$L/hashtag-follow.log" | tail -12 | hide
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
