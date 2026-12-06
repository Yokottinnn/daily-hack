#!/bin/bash
# x601（2026-12-06）: 作戦室の投稿予定カレンダー用の x-schedule.json を、いま 1 回書き出す（読むだけ・$0・LLM 不使用）。
# 毎日の書き出しは scripts/strategy-board/mac-weekly.sh の 2g（毎朝のジョブ）。ここは初回を待たずに作るためのもの。
set -uo pipefail
W="$HOME/.openclaw/workspace"; REPO="${DAILY_HACK_REPO:-${BLOG_REPO:-$HOME/projects/anta-baka-x/blog}}"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x601-x-schedule-now.md"; mkdir -p "$RDIR/board"
git -C "$REPO" fetch -q origin main 2>/dev/null
git -C "$REPO" show origin/main:scripts/strategy-board/x-schedule.mjs > "$W/.x-schedule.mjs" 2>/dev/null
{
echo "# x-schedule.json を書き出す（$(date '+%Y-%m-%d %H:%M') JST・\$0）"; echo '```'
"$NODE_BIN" "$W/.x-schedule.mjs" "$W/data/post_queue.json" "$RDIR/board/x-schedule.json" 2>&1
echo '```'
echo; echo "## 中身（text は先頭 40 字）"; echo '```json'
head -c 3500 "$RDIR/board/x-schedule.json" 2>/dev/null
echo; echo '```'
} > "$OUT" 2>&1
head -c 200 "$OUT"; exit 0
