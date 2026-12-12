#!/bin/bash
# x683（2026-12-12・読むだけ・$0）: x682 で止まっていたジョブを起動した後の結果を読む。各ログの直近の行（フォロー中の件数・解除・フォロー・返信候補）と、followed.json・キューの今日分、x-actions の今日の実数。他人のハンドルは伏せる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"
OUT="$RDIR/x683-read-after-restart.md"; mkdir -p "$RDIR"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-210; }
{ echo "# 再起動後の結果（$(date '+%F %T') JST・読むだけ）"; echo
for F in badge-followback follow-balance comment-warmup; do
  echo "## $F（最終更新 $(stat -f '%Sm' -t '%m-%d %H:%M' "$L/$F.log" 2>/dev/null)）"; echo '```'
  grep -a -E '2026-12-12T1[3-9]|2026-12-12T2' "$L/$F.log" | tail -22 | red; echo '```'; echo
done
echo "## 今日の実数（x-actions）"; echo '```'
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"; NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
git -C "$REPO" show origin/main:scripts/strategy-board/x-actions.mjs > "$RDIR/.x683.mjs" 2>/dev/null
"$NODE_BIN" "$RDIR/.x683.mjs" "$W" "$RDIR/.x683.json" >/dev/null 2>&1 && "$NODE_BIN" -e 'const d=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));d.days.slice(-4).forEach(x=>console.log(x.date+" フォロー "+x.follow+" 解除 "+x.unfollow+" コメント "+x.comment));console.log("最後のコメント: "+d.last_comment_at)' "$RDIR/.x683.json"
rm -f "$RDIR/.x683.mjs" "$RDIR/.x683.json"; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
