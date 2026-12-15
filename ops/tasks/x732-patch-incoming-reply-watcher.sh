#!/bin/bash
# x732（2026-12-15・$0）: incoming-reply-watcher.js を直す（利用者がダイアログで「広告・営業には返さないように直す」を選んだ）。ジョブは止めたまま（plist は .disabled のまま。再開は利用者に聞いてから）。
#  ①広告・営業・勧誘の語や URL を含む返信は、文面づくりに回さずに飛ばす ②プロンプトに「無視」の型を足し、広告・営業・関係ない返信は reply を空にして返さない／相手を責める・言い返す文は書かない ③生成後に「場違い」「関係ない」「広告出稿」などが入った文は出さない。元は .bak-x732。構文が通ったときだけ書き換える。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts/incoming-reply-watcher.js"; OUT="$RDIR/x732-patch-incoming-reply-watcher.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# incoming-reply-watcher.js の修正（$(date '+%F %T') JST）"; echo '```'
if grep -q "x732-no-ads" "$S"; then echo "もう入っている。変えない"
else
  cp "$S" "$S.bak-x732"
  "$NODE_BIN" -e '
const fs=require("fs");const [p,out]=process.argv.slice(1);let s=fs.readFileSync(p,"utf8");let n=0;
function rep(a,b,label){ if(!s.includes(a)){console.log("置き換え先が見つからない: "+label);process.exit(1);} s=s.replace(a,b); n++; console.log("OK "+label); }
// ② プロンプト
rep("出力フォーマット (JSON のみ):","【返さない（無視）】\n- 広告・営業・キャンペーンの宣伝・勧誘・自動投稿・自分の投稿と関係ない返信には返信しない。pattern を \"無視\" にして reply を空文字にする\n- 相手を責める・言い返す・「場違い」「関係ない」と言う文は絶対に書かない\n\n出力フォーマット (JSON のみ):","プロンプトに無視の型");
rep("\"pattern\": \"価値追加|共感|質問返し|肯定補足|反応\"","\"pattern\": \"価値追加|共感|質問返し|肯定補足|反応|無視\"","pattern の一覧");
// ① 広告・営業の語を含む返信は飛ばす
rep("    // Skip too short replies (likely 顔文字 or spam)","    // x732-no-ads: 広告・営業・勧誘の語や URL を含む返信は返さない（2026-12-14 に広告アカウントへ言い返す返信が出た）\n    if (/キャンペーン|広告|出稿|特典|プレゼント企画|フォロー&?RT|抽選で|副業|稼げ|稼ぐ|無料相談|お問い合わせ|DM(ください|して)|公式LINE|限定公開|#PR|https?:\\/\\/|t\\.co\\//.test(r.text)) { log(`  skip @${r.author}: 広告・営業の語を含む（x732-no-ads）`); continue; }\n    // Skip too short replies (likely 顔文字 or spam)","広告・営業の語を飛ばす");
// ③ 生成後の検査
rep("    log(`    generated [${replyData.pattern}]: \"${replyData.reply}\"`);","    log(`    generated [${replyData.pattern}]: \"${replyData.reply}\"`);\n    if (replyData.pattern === \"無視\" || !String(replyData.reply || \"\").trim() || /場違い|関係ない|関係なさ|広告出稿|営業アカウント/.test(replyData.reply)) { log(`    skip: 無視・空・責める文（x732-no-ads）`); continue; }","生成後の検査");
fs.writeFileSync(out,s);console.log("書き換え案を作った（"+n+" か所）");' "$S" "$W/scripts/incoming-reply-watcher.chk.js" 2>&1
  if [ -f "$W/scripts/incoming-reply-watcher.chk.js" ] && "$NODE_BIN" --check "$W/scripts/incoming-reply-watcher.chk.js" 2>&1; then mv "$W/scripts/incoming-reply-watcher.chk.js" "$S"; echo "書き換えた。元は $S.bak-x732"; else rm -f "$W/scripts/incoming-reply-watcher.chk.js"; echo "構文が通らない／置き換えに失敗。変えない"; fi
fi
grep -c "x732-no-ads" "$S" | head -1
echo "plist: $(ls "$HOME/Library/LaunchAgents" | grep "incoming-reply-watcher.plist" | head -2 | tr '\n' ' ')（止めたまま）"
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
