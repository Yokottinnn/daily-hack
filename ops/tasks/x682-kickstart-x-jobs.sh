#!/bin/bash
# x682（2026-12-12）: 旧 testid の後付け（x681）が効いたので（フォロー中の一覧が 15 件・UserCell が見えた・ホームの投稿 10 件）、止まっていたフォロー・解除・返信のジョブを今すぐ 1 回ずつ動かす（kickstart）。各ジョブの間隔の決まり（x-action-pacer・jitter）はそのまま働く。**実行そのものは各ジョブが行う。ここでは起動するだけ。** 結果は x683 で読む。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x682-kickstart-x-jobs.md"; mkdir -p "$RDIR"
{ echo "# 止まっていたジョブを起動（$(date '+%F %T') JST）"; echo '```'
for J in ai.openclaw.badge-followback ai.openclaw.follow-balance ai.openclaw.comment-warmup; do
  launchctl print "gui/$(id -u)/$J" >/dev/null 2>&1 || { echo "$J: 載っていない（起動しない）"; continue; }
  launchctl kickstart -k "gui/$(id -u)/$J" 2>&1 | head -2
  sleep 2
  echo "$J: 起動した → $(launchctl print "gui/$(id -u)/$J" 2>/dev/null | grep -E '^\s+(state|runs) ' | tr -s ' \t' ' ' | tr '\n' ';')"
done
echo '```'; } > "$OUT" 2>&1
head -c 400 "$OUT"; exit 0
