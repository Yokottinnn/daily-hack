#!/bin/bash
# x592（2026-12-05・読むだけ・$0）: フォロワー数の記録（follower-snapshots）が 12/4 に 465 と、前日 616 から 151 減った値を記録した（実数は 790 前後）。記録のコードを読む。何も書き換えない。ハンドルは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; OUT="${OPS_REPORT_DIR:-/tmp}/x592-read-follower-snapshot-code.md"
{
echo "# follower-snapshot のコード（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
echo; echo "## plist の実行コマンド"; echo '```'
P="$HOME/Library/LaunchAgents/ai.openclaw.follower-snapshot.plist"; [ -f "$P" ] || P="$(ls "$HOME"/Library/LaunchAgents/*follower-snapshot*.plist 2>/dev/null | head -1)"
echo "plist: ${P#$HOME/}"; grep -A8 'ProgramArguments' "$P" 2>/dev/null | sed "s#$HOME#~#g" | head -14
echo '```'
S="$(grep -A8 'ProgramArguments' "$P" 2>/dev/null | grep -oE '[^<>]*follower[-_]snapshot[^<>]*\.(js|sh|cjs|mjs)' | head -1)"
[ -n "$S" ] || S="$(ls "$W"/scripts/*follower-snapshot* 2>/dev/null | head -1)"
echo; echo "## スクリプト: ${S/#$HOME/~}"; echo '```'
if [ -n "$S" ] && [ -f "$S" ]; then wc -l "$S"; awk '{printf "%d: %s\n", NR, $0}' "$S" | cut -c1-210 | head -150; else echo "見つからない"; fi
echo '```'
echo; echo "## 直近の記録の件数だけ（日付・count・followers 配列の長さ）"; echo '```'
for f in $(ls -t "$W/data/follower-snapshots"/*.json 2>/dev/null | head -8); do node -e 'const j=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));console.log(require("path").basename(process.argv[1]),"count",j.count,"配列",(j.followers||[]).length,"取得",j.taken_at)' "$f" 2>&1; done
echo '```'
echo; echo "## ログの末尾"; echo '```'
tail -n 20 "$W/logs/follower-snapshot.log" 2>/dev/null | cut -c1-200
echo '```'
} 2>&1 | perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g' > "$OUT"
head -c 300 "$OUT"; exit 0
