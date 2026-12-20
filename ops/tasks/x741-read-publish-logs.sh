#!/bin/bash
# x741（2026-12-20・読むだけ・$0）: 予約した投稿（12/16 Jリーグ・12/17 シャトル・12/18 ライブ・12/19 来日）が出なかった理由を、各ジョブのログ末尾から読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; L="$HOME/.openclaw/workspace/logs"; OUT="$RDIR/x741-read-publish-logs.md"; mkdir -p "$RDIR"
{ echo "# 予約ジョブのログ（$(date '+%F %T') JST・読むだけ）"
for n in live-2027 artists-2027 teamlab-shuttle jleague-attendance wish-neon-park; do
  echo; echo "## $n"; echo '```'
  f="$(ls -t "$L"/publish-${n}*oneshot*.log 2>/dev/null | head -1)"
  if [ -z "$f" ]; then echo "ログが無い（ジョブが一度も走っていない可能性）"; ls "$L" 2>/dev/null | grep -a "$n" | head -3; else echo "$f"; tail -25 "$f" | sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-220; fi
  echo '```'
done; } > "$OUT" 2>&1
head -c 200 "$OUT"; exit 0
