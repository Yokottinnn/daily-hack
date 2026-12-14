#!/bin/bash
# x721（2026-12-14・読むだけ・$0）: 相互の解除ジョブ（mutual-prune）が 12/10 から「自分のハンドルが読めない」で止まっている。ハンドルを読む部分のソースと、同じ事を動いている follow-balance がどう読んでいるかを読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x721-mutual-prune-me.md"; mkdir -p "$RDIR"
{ echo "# mutual-prune の自分のハンドル読み取り（$(date '+%F %T') JST・読むだけ）"; echo
P="$W/scripts/mutual-prune.js"; echo "## mutual-prune.js 90〜152 行"; echo '```'; sed -n '90,152p' "$P" | cut -c1-200; echo '```'; echo
echo "## ハンドルを読む箇所（mutual-prune・follow-balance）"; echo '```'
grep -n "AppTabBar_Profile_Link\|SideNav_AccountSwitcher\|getSelfHandle\|selfHandle\|const me\b\|let me\b\|me =" "$P" "$W/scripts/follow-balance.js" 2>/dev/null | cut -c1-220 | head -20
echo '```'; echo
echo "## shim が付ける印（ハンドルに関するもの）"; echo '```'; grep -n "AppTabBar\|AccountSwitcher\|Profile_Link\|UserAvatar" "$W/lib/x-testid-shim.js" 2>/dev/null | cut -c1-200 | head; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
