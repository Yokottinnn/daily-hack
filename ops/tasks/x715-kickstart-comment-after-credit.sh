#!/bin/bash
# x715（2026-12-13）: 利用者が API の残高を足した（x710 は残高不足で文面の生成が 5 件とも失敗）あと、返信ジョブ comment-warmup を 1 回起動し、候補が出て返信できたかをログで読む（返信は確認なしで出してよい決まり。文面生成は従来どおりの API 課金）。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"; OUT="$RDIR/x715-comment-after-credit.md"; mkdir -p "$RDIR"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-210; }
launchctl kickstart -k "gui/$(id -u)/ai.openclaw.comment-warmup" >/dev/null 2>&1
sleep 280
{ echo "# 返信ジョブの再開（$(date '+%F %T') JST）"; echo; echo "## comment-warmup"; echo '```'; tail -20 "$L/comment-warmup.log" | red; echo '```'; echo; echo "## comment-orchestrator"; echo '```'; tail -30 "$L/comment-orchestrator.log" 2>/dev/null | red; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
