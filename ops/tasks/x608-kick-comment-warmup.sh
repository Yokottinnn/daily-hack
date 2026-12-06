#!/bin/bash
# x608（2026-12-06）: Console のクレジットが追加されたので、返信（comment-warmup）を今すぐ 1 回走らせて、文面の生成が通るかを確かめる。費用: 返信 1 件約 \$0.004（Haiku 4.5・推定）、1 回 5 件で約 \$0.02。ハンドルは伏せる。
# 返信の文面の決まり（x-reply-style・tone-gate）はスクリプト側のまま。ここでは起動するだけ。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"; UIDN="$(id -u)"
OUT="${OPS_REPORT_DIR:-/tmp}/x608-kick-comment-warmup.md"
hide() { sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | cut -c1-230; }
{
echo "# 返信を今すぐ 1 回走らせる（$(date '+%Y-%m-%d %H:%M') JST）"
N0="$(wc -l < "$L/comment-warmup.log" 2>/dev/null | tr -d ' ')"; echo "起動前のログ行数: ${N0:-0}"
launchctl kickstart -k "gui/$UIDN/ai.openclaw.comment-warmup" 2>&1 | head -2; echo "kickstart rc=$?"
t0=$(date +%s)
while [ $(( $(date +%s) - t0 )) -lt 200 ]; do
  sleep 10
  grep -q 'orchestrator done' <(tail -n +"$(( ${N0:-0} + 1 ))" "$L/comment-warmup.log" 2>/dev/null) && break
done
echo; echo "## 起動後のログ（新しい行）"; echo '```'
tail -n +"$(( ${N0:-0} + 1 ))" "$L/comment-warmup.log" 2>/dev/null | hide | tail -40
echo '```'
echo; echo "## 生成の失敗が残っているか（新しい行の中）"; echo '```'
tail -n +"$(( ${N0:-0} + 1 ))" "$L/comment-warmup.log" 2>/dev/null | grep -c 'credit balance is too low' | head -1
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
