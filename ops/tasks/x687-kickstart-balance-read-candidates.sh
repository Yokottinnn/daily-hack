#!/bin/bash
# x687（2026-12-12）: x686 で直した解除をもう一度走らせて結果を読む（follow-balance の kickstart・上限は決まりの範囲）。あわせて、返信の候補探し（comment-orchestrator）が「no candidates」になる理由を読む（ソースの該当部分・読むだけ）。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts"; L="$W/logs"
OUT="$RDIR/x687-balance-and-candidates.md"; mkdir -p "$RDIR"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-240; }
launchctl kickstart -k "gui/$(id -u)/ai.openclaw.follow-balance" >/dev/null 2>&1
{ echo "# 解除の再実行と候補探しの原因（$(date '+%F %T') JST）"; echo
echo "## comment-orchestrator.sh の流れ（候補を取る行）"; echo '```'
grep -a -n -E "node |candidates|\.js|search|following|home" "$S/comment-orchestrator.sh" | head -40 | red; echo '```'; echo
} > "$OUT"
sleep 240
{ echo "## follow-balance（再実行後）"; echo '```'
grep -a -E '2026-12-12T1[4-9]|2026-12-12T2|2026-12-13T' "$L/follow-balance.log" | tail -30 | red; echo '```'; } >> "$OUT"
head -c 300 "$OUT"; exit 0
