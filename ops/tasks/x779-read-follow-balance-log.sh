#!/bin/bash
# x779（2026-12-28・読むだけ・$0）: フォロー比率が警戒線を超えている原因を見る。follow-balance のログ末尾と、直近の解除の件数を読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x779-read-follow-balance-log.md"; mkdir -p "$RDIR"
{ echo "# follow-balance のログ（$(date '+%F %T') JST・読むだけ・\$0）"
for f in "$W/logs/follow-balance.log" "$W/logs/follow-balance-out.log" "$W/logs/mutual-prune.log"; do
  echo; echo "## $(basename "$f")"; echo '```'
  if [ -f "$f" ]; then tail -40 "$f" | cut -c1-200; else echo "ファイルなし"; fi
  echo '```'
done
echo; echo "## 直近 24 時間の「解除」行の数"; echo '```'
for f in "$W/logs/follow-balance.log" "$W/logs/mutual-prune.log"; do [ -f "$f" ] && printf '%s: %s 行（unfollow を含む）\n' "$(basename "$f")" "$(grep -ci 'unfollow\|解除' "$f" | head -1)"; done
echo '```'; echo; echo "何も押していない。LLM 不使用・\$0。"; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
