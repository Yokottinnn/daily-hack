#!/bin/bash
# x733（2026-12-15・$0）: 受け取った返信への自動返信（incoming-reply-watcher）の「返信相手を自動でフォローする」部分を止め、そのうえでジョブを再開する（利用者がダイアログで「返信相手を自動でフォローする部分を止めてから再開する」を選んだ。広告・フォロバしない相手を押さない決まり＝最上位ルール 19）。follow-handle の呼び出しを、環境変数 INCOMING_REPLY_FOLLOW=1 のときだけ動くようにする（既定は動かない）。元は .bak-x733。構文が通ったときだけ書き換え、通ったら plist を戻して bootstrap し、print で確かめる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts/incoming-reply-watcher.js"; OUT="$RDIR/x733-incoming-reply-no-follow.md"; mkdir -p "$RDIR"
LA="$HOME/Library/LaunchAgents"; U="$(id -u)"; L="ai.openclaw.incoming-reply-watcher"; P="$LA/$L.plist"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 返信相手のフォローを止めて再開（$(date '+%F %T') JST）"; echo '```'
OKP=0
if grep -q "x733-no-follow" "$S"; then echo "フォローの停止はもう入っている"; OKP=1
else
  cp "$S" "$S.bak-x733"
  "$NODE_BIN" -e '
const fs=require("fs");const [p,out]=process.argv.slice(1);let s=fs.readFileSync(p,"utf8");
const re=/(\n[ \t]*)try \{([ \t]*\n[ \t]*const followOut = execSync)/;
if(!re.test(s)){console.log("フォローの呼び出しが見つからない。変えない");process.exit(1);}
s=s.replace(re,(m,a,b)=>a+"/* x733-no-follow: 返信相手を自動でフォローしない（INCOMING_REPLY_FOLLOW=1 のときだけ） */"+a+"if (process.env.INCOMING_REPLY_FOLLOW === \"1\") try {"+b);
fs.writeFileSync(out,s);console.log("書き換え案を作った");' "$S" "$W/scripts/incoming-reply-watcher.chk.js" 2>&1
  if [ -f "$W/scripts/incoming-reply-watcher.chk.js" ] && "$NODE_BIN" --check "$W/scripts/incoming-reply-watcher.chk.js" 2>&1; then mv "$W/scripts/incoming-reply-watcher.chk.js" "$S"; echo "書き換えた。元は $S.bak-x733"; OKP=1; else rm -f "$W/scripts/incoming-reply-watcher.chk.js"; echo "構文が通らない／置き換えに失敗。変えない。再開もしない"; fi
fi
grep -n "x733-no-follow\|x732-no-ads" "$S" | cut -c1-120 | head -4
echo '```'; echo; echo "## 再開"; echo '```'
if [ "$OKP" = "1" ]; then
  if [ -f "$P.disabled" ] && [ ! -f "$P" ]; then mv "$P.disabled" "$P"; echo "plist を戻した"; elif [ -f "$P" ]; then echo "plist はもう戻っている"; else echo "plist が無い"; fi
  if [ -f "$P" ]; then BS="$(launchctl bootstrap "gui/$U" "$P" 2>&1)"; echo "bootstrap rc=$? $(printf '%s' "$BS" | head -1)"
    if launchctl print "gui/$U/$L" >/dev/null 2>&1; then echo "→ **載っている**"; launchctl print "gui/$U/$L" 2>/dev/null | grep -E "^\s+(state|runs|path) " | head -3; else echo "→ **載っていない**"; fi; fi
else echo "修正が入っていないので再開しない"; fi
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
