#!/bin/bash
# x594（2026-12-05）: 利用者が選んだ解除の戦略を入れる。費用 $0・LLM 不使用。
# 利用者の選択（2026-12-05）: 1 日 25 件前後／順番は ①片思い ②休眠 ④未認証で反応の無い相互（③大きいアカウントは選ばれていない）。認証済みの相互・ホワイトリスト・反応をくれた人・フォローして 3 日以内は外さない。
# 読んだ現状（x593）: follow-balance は 1 日 3 回 × 上限 20 ＝ 最大 60、mutual-prune は 1 日 3 回 × 上限 8 ＝ 最大 24。合計の上限が 84 で、選ばれた 25 を大きく超える（覚えの誤りが直ったので、候補が戻ると実際に出る量）。
# 直し: follow-balance の MAX_UNFOLLOW 20→6（1 日 3 回で 18）／mutual-prune の MAX_UNFOLLOW 8→2（1 日 3 回で 6）＝合計 24。BIG_FOLLOWERS を大きい値にして『大きいアカウント』の段（③）を外す。
# あわせて follower-snapshot.js: 前日の 8 割未満しか読めなかった日は記録しない（12/4 に 465 という途中の値を記録した）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; LA="$HOME/Library/LaunchAgents"; UIDN="$(id -u)"; PB=/usr/libexec/PlistBuddy
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x594-set-unfollow-pace.md"
setenv() { # plist key value
  if "$PB" -c "Print :EnvironmentVariables:$2" "$1" >/dev/null 2>&1; then "$PB" -c "Set :EnvironmentVariables:$2 $3" "$1"; else "$PB" -c "Add :EnvironmentVariables:$2 string $3" "$1"; fi
}
reload() { # label
  launchctl bootout "gui/$UIDN/$1" 2>/dev/null
  BS="$(launchctl bootstrap "gui/$UIDN" "$LA/$1.plist" 2>&1)"; echo "  bootstrap rc=$? $(printf '%s' "$BS" | head -1)"
  launchctl print "gui/$UIDN/$1" >/dev/null 2>&1 && echo "  → 載っている（print で確認）" || echo "  → **載っていない**"
}
{
echo "# 解除のペースを入れる（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo; echo "## 1. follow-balance（上限 20→6・大きいアカウントの段を外す）"; echo '```'
P="$LA/ai.openclaw.follow-balance.plist"
if [ -f "$P" ]; then cp -p "$P" "$P.bak-x594" && echo "バックアップ: ${P#$HOME/}.bak-x594"
  setenv "$P" MAX_UNFOLLOW 6; setenv "$P" BIG_FOLLOWERS 99999999
  "$PB" -c "Print :EnvironmentVariables" "$P" | grep -E 'MAX_UNFOLLOW|MIN_UNFOLLOW|BIG_FOLLOWERS|GRACE_DAYS'
  reload ai.openclaw.follow-balance
  launchctl print "gui/$UIDN/ai.openclaw.follow-balance" 2>/dev/null | grep -E 'MAX_UNFOLLOW|BIG_FOLLOWERS' | head -3
else echo "plist が無い"; fi
echo '```'
echo; echo "## 2. mutual-prune（上限 8→2）"; echo '```'
P="$LA/ai.openclaw.mutual-prune.plist"
if [ -f "$P" ]; then cp -p "$P" "$P.bak-x594" && echo "バックアップ: ${P#$HOME/}.bak-x594"
  setenv "$P" MAX_UNFOLLOW 2
  "$PB" -c "Print :EnvironmentVariables" "$P" | grep -E 'MAX_UNFOLLOW|GRACE_DAYS'
  reload ai.openclaw.mutual-prune
  launchctl print "gui/$UIDN/ai.openclaw.mutual-prune" 2>/dev/null | grep -E 'MAX_UNFOLLOW' | head -2
else echo "plist が無い"; fi
echo '```'
echo; echo "## 3. follower-snapshot.js（前日の 8 割未満は記録しない）"; echo '```'
S="$W/scripts/follower-snapshot.js"
if grep -q 'x594: 取り込みが途中' "$S" 2>/dev/null; then echo "もう直してある（x594）"; else
cp -p "$S" "$S.bak-x594"
PATCH="$W/scripts/.x594-patch.js"
cat > "$PATCH" <<'PJS'
const fs = require("fs"); const p = process.argv[2]; const s = fs.readFileSync(p, "utf8");
const anchor = String.raw`  return Array.from(handles);
}`;
const n = s.split(anchor).length - 1;
if (n !== 1) { console.log("FAIL 一致が " + n + " 件"); process.exit(3); }
const add = String.raw`  // x594: 前日の 8 割未満しか読めなかった日は、取り込みが途中で止まったとみなして記録しない（2026-12-04 に 616→465 の途中の値を記録した）
  try {
    const today0 = new Date().toISOString().slice(0, 10);
    const files = fs.readdirSync(SNAPSHOT_DIR).filter((f) => /^\d{4}-\d{2}-\d{2}\.json$/.test(f) && f !== today0 + ".json").sort();
    if (files.length) {
      const prevN = (JSON.parse(fs.readFileSync(path.join(SNAPSHOT_DIR, files[files.length - 1]), "utf8")).followers || []).length;
      if (prevN > 0 && handles.size < prevN * 0.8) throw new Error("x594: 取り込みが途中で止まった（" + handles.size + " 件 / 前回 " + prevN + " 件）。記録しない");
    }
  } catch (e) { if (/x594/.test(String(e.message))) throw e; }
  return Array.from(handles);
}`;
fs.writeFileSync(p + ".x594tmp", s.replace(anchor, () => add));
console.log("OK 置き換えを書いた（一時ファイル）");
PJS
"$NODE_BIN" "$PATCH" "$S" 2>&1; RC=$?; rm -f "$PATCH"
if [ "$RC" -ne 0 ]; then echo "置き換えに失敗（$RC）。元のまま"; else
  cp "$S.x594tmp" "$W/scripts/.x594-check.js" && "$NODE_BIN" --check "$W/scripts/.x594-check.js" 2>&1 | head -4; CRC=${PIPESTATUS[0]}; rm -f "$W/scripts/.x594-check.js"
  if [ "$CRC" -ne 0 ]; then echo "構文エラー。元のまま"; rm -f "$S.x594tmp"; else mv "$S.x594tmp" "$S" && echo "置き換えた（構文 OK）"; fi
fi
fi
echo '```'
echo; echo "## 戻すとき"; echo '```bash'
echo "for l in follow-balance mutual-prune; do launchctl bootout gui/$UIDN/ai.openclaw.\$l; cp -p \"$LA/ai.openclaw.\$l.plist.bak-x594\" \"$LA/ai.openclaw.\$l.plist\"; launchctl bootstrap gui/$UIDN \"$LA/ai.openclaw.\$l.plist\"; done; cp -p \"$W/scripts/follower-snapshot.js.bak-x594\" \"$W/scripts/follower-snapshot.js\""
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
