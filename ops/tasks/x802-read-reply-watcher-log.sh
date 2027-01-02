#!/bin/bash
# x802（2027-01-03・読むだけ・$0）: 自分の投稿に付いた返信（1/1 12:12 の別アカウントの返信）を、受信リプ返信の仕組み（incoming-reply-watcher）が拾ったか・返したか・見送ったかをログから読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x802-reply-watcher-log.md"; mkdir -p "$RDIR"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g'; }
{ echo "# incoming-reply-watcher のログ（$(date '+%F %T') JST・読むだけ）"
L="$(ls -t "$W"/logs/*incoming-reply* "$HOME"/.openclaw/logs/*incoming-reply* "$W"/*.log 2>/dev/null | grep -i incoming | head -2)"
echo "対象ログ: $L"
for f in $L; do echo; echo "## $f（1/1 の 12:00〜13:30 周辺）"; echo '```'
grep -E "2027-01-01T0[3-4]|2027-01-01 1[2-3]:|2138835700766355578|01/01 1[2-3]" "$f" | cut -c1-260 | clean | head -40
echo '```'; echo "## 末尾 15 行"; echo '```'; tail -15 "$f" | cut -c1-220 | clean; echo '```'; done
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
