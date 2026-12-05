#!/bin/bash
# x593（2026-12-05・読むだけ・$0）: 利用者が『1 日 25 件前後・①片思い ②休眠 ④未認証で反応の無い相互の順』を選んだ。設定を入れる前に、いまの設定（plist の環境変数・上限の計算）と、フォロワー数の記録のコードを読む。何も書き換えない。ハンドルとトークンは伏せる。
set -uo pipefail
W="$HOME/.openclaw/workspace"; LA="$HOME/Library/LaunchAgents"; OUT="${OPS_REPORT_DIR:-/tmp}/x593-read-unfollow-settings.md"
hide() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(xox[abp]-|sk-ant-|sk-)[A-Za-z0-9_-]{6,}/<伏せ>/g'; }
{
echo "# 解除まわりの設定（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
for lb in follow-balance mutual-prune badge-followback; do
  echo; echo "## plist: ai.openclaw.$lb（環境変数と起動時刻）"; echo '```'
  P="$LA/ai.openclaw.$lb.plist"; [ -f "$P" ] || P="$(ls "$LA"/*"$lb"*.plist 2>/dev/null | head -1)"
  if [ -f "$P" ]; then plutil -p "$P" 2>/dev/null | grep -vE 'TOKEN|SECRET|PASSWORD|KEY' | sed "s#$HOME#~#g" | head -40; else echo "plist が無い"; fi
  echo '```'
done
F="$W/scripts/follow-balance.js"
echo; echo "## follow-balance.js: 1 回の上限（quota）と目標比率の計算（330〜440 行）"; echo '```'
awk 'NR>=330 && NR<=440 {printf "%d: %s\n", NR, $0}' "$F" | cut -c1-220
echo '```'
echo; echo "## follow-balance.js: 設定を読む定数（先頭 125 行のうち環境変数を読む行）"; echo '```'
awk 'NR<=125 && /process\.env/ {printf "%d: %s\n", NR, $0}' "$F" | cut -c1-200
echo '```'
S="$W/scripts/follower-snapshot.js"
echo; echo "## follower-snapshot.js（先頭から 140 行）"; echo '```'
if [ -f "$S" ]; then wc -l "$S"; awk 'NR<=140 {printf "%d: %s\n", NR, $0}' "$S" | cut -c1-210; else echo "見つからない"; fi
echo '```'
} 2>&1 | hide > "$OUT"
head -c 300 "$OUT"; exit 0
