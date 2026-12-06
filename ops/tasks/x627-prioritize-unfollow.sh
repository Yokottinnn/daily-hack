#!/bin/bash
# x627（2026-12-07）: 利用者が選んだ「解除を優先して比率を戻す」。費用 $0・LLM 不使用。
# 利用者の選択（2026-12-07）: 競合経由のフォローを 1 日 8 件までに下げ、比率が帯に戻るまで解除を優先する。戻ったら 20 件に戻す。
# やること: ① competitor-follower-follow の COMPETITOR_FOLLOW_DAILY_CAP を 20→8（バックアップ付き・載ったことを print で確認）② 解除が 12/5 に 0 件・12/6 に 12 件だった理由を follow-balance・mutual-prune のログで読む（上限を上げる前に、止めている真因を見る・最上位ルール 20）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; L="$W/logs"; LA="$HOME/Library/LaunchAgents"; UIDN="$(id -u)"; PB=/usr/libexec/PlistBuddy
OUT="${OPS_REPORT_DIR:-/tmp}/x627-prioritize-unfollow.md"
{
echo "# 解除を優先する（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo; echo "## 1. 競合経由のフォロー上限 20→8"; echo '```'
LAB=ai.openclaw.competitor-follower-follow; P="$LA/$LAB.plist"
if [ -f "$P" ]; then cp -p "$P" "$P.bak-x627" && echo "バックアップ: ${P#$HOME/}.bak-x627"
  if "$PB" -c "Print :EnvironmentVariables:COMPETITOR_FOLLOW_DAILY_CAP" "$P" >/dev/null 2>&1; then "$PB" -c "Set :EnvironmentVariables:COMPETITOR_FOLLOW_DAILY_CAP 8" "$P"; else "$PB" -c "Add :EnvironmentVariables:COMPETITOR_FOLLOW_DAILY_CAP string 8" "$P"; fi
  "$PB" -c "Print :EnvironmentVariables" "$P" | grep -E 'COMPETITOR_FOLLOW_DAILY_CAP'
  launchctl bootout "gui/$UIDN/$LAB" 2>/dev/null
  BS="$(launchctl bootstrap "gui/$UIDN" "$P" 2>&1)"; echo "  bootstrap rc=$? $(printf '%s' "$BS" | head -1)"
  if launchctl print "gui/$UIDN/$LAB" >/dev/null 2>&1; then echo "  → 載っている（print で確認）"; launchctl print "gui/$UIDN/$LAB" 2>/dev/null | grep -E 'COMPETITOR_FOLLOW_DAILY_CAP' | head -2; else echo "  → **載っていない**"; fi
else echo "plist が無い"; fi
echo '```'
echo; echo "## 2. 解除が少ない理由（follow-balance の 12/5・12/6 の行・日付は UTC）"; echo '```'
grep -a -E '^\[2026-12-0[4-6]' "$L/follow-balance.log" 2>/dev/null | grep -aiE '比率|候補|ratio|外す|外した|skip|見送|error|Error|上限|cap|猶予' | cut -c1-170 | sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | tail -50
echo '```'
echo; echo "## 3. mutual-prune の 12/5・12/6 の行"; echo '```'
grep -a -E '^\[2026-12-0[4-6]' "$L/mutual-prune.log" 2>/dev/null | grep -aE 'start|done|候補|skip|見送|error|Error' | cut -c1-170 | sed -E 's/@[A-Za-z0-9_]+/@<伏せ>/g' | tail -20
echo '```'
echo; echo "## 取り消すとき"; echo '```bash'
echo "launchctl bootout gui/$UIDN/ai.openclaw.competitor-follower-follow; cp -p \"$P.bak-x627\" \"$P\"; launchctl bootstrap gui/$UIDN \"$P\""
echo '```'
echo; echo "**LLM を呼んでいない（\$0／回・\$0／日・\$0／月）。**"
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
