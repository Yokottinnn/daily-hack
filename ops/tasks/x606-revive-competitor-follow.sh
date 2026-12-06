#!/bin/bash
# x606（2026-12-06）: 自分から探してフォローする経路（competitor-follower-follow）を復活させる。費用 $0・LLM 不使用。
# 読んだ原因（x604・x605）: 候補 23 人を 30 秒おきに全員試すが、間隔の決まり（x-action-pacer）が「空かない」と follow-handle.js が exit 1 で返す → 「❌ exec err」で候補を使い捨てていた。1 日 ✅0〜5・❌7〜60。起動も 1 日 2 回だけ。
# 直し: ① 「間隔の決まりで空かない（"step":"paced"）」ときは残りを捨てず、その回を終える（次の回で続き）。② 起動を 1 日 2 回 → 6 回に（決まりが 1 回あたりの件数と間隔を決めるので、数は人の動きの範囲に収まる）。押す相手の条件（認証済みの個人・比率 0.7 以上・フォロワー 4,999 以下・x599 の除外）は変えない。
set -uo pipefail
W="$HOME/.openclaw/workspace"; S="$W/scripts/competitor-follower-follow.js"; LA="$HOME/Library/LaunchAgents"; UIDN="$(id -u)"; PB=/usr/libexec/PlistBuddy
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
LBL="ai.openclaw.competitor-follower-follow"; P="$LA/$LBL.plist"
OUT="${OPS_REPORT_DIR:-/tmp}/x606-revive-competitor-follow.md"
{
echo "# 競合フォロワー経由のフォローを復活させる（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo; echo "## 1. スクリプト（捨てずに次の回へ）"; echo '```'
if grep -q 'x606:' "$S" 2>/dev/null; then echo "もう直してある（x606）"; else
cp -p "$S" "$S.bak-x606" && echo "バックアップ: ${S#$HOME/}.bak-x606"
PATCH="$W/scripts/.x606-patch.js"
cat > "$PATCH" <<'PJS'
const fs = require("fs"); const p = process.argv[2]; const s = fs.readFileSync(p, "utf8");
const anchor = "      log(`  @${h}: ❌ exec err`);";
const n = s.split(anchor).length - 1;
if (n !== 1) { console.log("FAIL 一致が " + n + " 件"); process.exit(3); }
const add = anchor + "\n      // x606: 間隔の決まり（x-action-pacer）で空かなかったときは、残りの候補を捨てずにこの回を終える（次の回で続ける）\n      if (/\"step\":\"paced\"/.test(String((e && e.stdout) || \"\"))) { log(\"  → 間隔の決まりで空かない。残りの候補は次の回へ（捨てない）\"); break; }";
fs.writeFileSync(p + ".x606tmp", s.replace(anchor, () => add));
console.log("OK 置き換えを書いた（一時ファイル）");
PJS
"$NODE_BIN" "$PATCH" "$S" 2>&1; RC=$?; rm -f "$PATCH"
if [ "$RC" -ne 0 ]; then echo "置き換えに失敗（$RC）。元のまま"; else
  cp "$S.x606tmp" "$W/scripts/.x606-check.js" && "$NODE_BIN" --check "$W/scripts/.x606-check.js" 2>&1 | head -4; CRC=${PIPESTATUS[0]}; rm -f "$W/scripts/.x606-check.js"
  if [ "$CRC" -ne 0 ]; then echo "構文エラー。元のまま"; rm -f "$S.x606tmp"; else mv "$S.x606tmp" "$S" && echo "置き換えた（構文 OK）"; fi
fi
fi
grep -n 'x606' "$S" | cut -c1-160
echo '```'
echo; echo "## 2. 起動時刻（1 日 2 回 → 6 回）"; echo '```'
if [ -f "$P" ]; then
  cp -p "$P" "$P.bak-x606" && echo "バックアップ: ${P#$HOME/}.bak-x606"
  "$PB" -c "Delete :StartCalendarInterval" "$P" 2>&1 | head -1
  "$PB" -c "Add :StartCalendarInterval array" "$P"
  i=0; for hm in "9 38" "11 27" "13 44" "16 12" "18 31" "20 47"; do set -- $hm
    "$PB" -c "Add :StartCalendarInterval:$i dict" "$P"; "$PB" -c "Add :StartCalendarInterval:$i:Hour integer $1" "$P"; "$PB" -c "Add :StartCalendarInterval:$i:Minute integer $2" "$P"; i=$((i+1)); done
  plutil -lint "$P" 2>&1 | head -1
  launchctl bootout "gui/$UIDN/$LBL" 2>/dev/null
  BS="$(launchctl bootstrap "gui/$UIDN" "$P" 2>&1)"; echo "bootstrap rc=$? $(printf '%s' "$BS" | head -1)"
  launchctl print "gui/$UIDN/$LBL" >/dev/null 2>&1 && echo "→ 載っている（print で確認）" || echo "→ **載っていない**"
  "$PB" -c "Print :StartCalendarInterval" "$P" | tr -s ' \n' ' ' | cut -c1-400; echo
else echo "plist が無い"; fi
echo '```'
echo; echo "## 戻すとき"; echo '```bash'
echo "cp -p \"$S.bak-x606\" \"$S\"; launchctl bootout gui/$UIDN/$LBL; cp -p \"$P.bak-x606\" \"$P\"; launchctl bootstrap gui/$UIDN \"$P\""
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
