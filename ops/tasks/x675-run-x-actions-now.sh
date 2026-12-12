#!/bin/bash
# x675（2026-12-12・$0）: 作戦室の「X の動き」用の x-actions.json を、いますぐ作って reports/board/ に置く（mac-weekly の朝 6:59 を待たない）。読むだけ・LLM 不使用。他人のハンドルは出さない（件数だけ）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; mkdir -p "$RDIR/board"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
git -C "$REPO" fetch -q origin main 2>/dev/null || true
git -C "$REPO" show origin/main:scripts/strategy-board/x-actions.mjs > "$RDIR/.x675.mjs" 2>/dev/null
OUT="$RDIR/x675-run-x-actions-now.md"
{ echo "# X の動き（日別）（$(date '+%F %T') JST・読むだけ・\$0）"; echo '```'
if [ -s "$RDIR/.x675.mjs" ]; then "$NODE_BIN" "$RDIR/.x675.mjs" "$W" "$RDIR/board/x-actions.json" 2>&1; else echo "x-actions.mjs が origin/main に無い"; fi
echo '```'
if [ -s "$RDIR/board/x-actions.json" ]; then echo '```'; "$NODE_BIN" -e 'const d=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));console.log("日 | フォロー | 解除 | コメント");d.days.slice(-14).forEach(x=>console.log(x.date+" | "+x.follow+" | "+x.unfollow+" | "+x.comment));console.log("最後のコメント: "+d.last_comment_at);console.log("注: "+JSON.stringify(d.notes))' "$RDIR/board/x-actions.json"; echo '```'; fi
} > "$OUT" 2>&1
rm -f "$RDIR/.x675.mjs"; head -c 400 "$OUT"; exit 0
