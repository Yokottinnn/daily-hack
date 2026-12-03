#!/bin/bash
# **新豊洲のクリスマスマーケット入場無料を、投稿ボタンが押せるまで待ってもう 1 回出す（x570）。**
# x569 は ALT まで入ったが、X の投稿ボタンが押せない（aria-disabled）まま止まった（出ていない）。画像の処理待ちを疑う。
# 直し: post-via-playwright.js の「押せるか確かめる」の前に、押せるようになるまで最大 30 秒待つ。押せないままなら画面を撮って残す。ほかは触らない。
# 利用者（2026-12-03 チャット）:「非常に細かい修正であとも確認する必要ないので、リンクを追加してくれたら、後はもうこの後すぐ投稿していいよ／すぐにとうこうして」。続けてダイアログで「ボタンが押せるまで待って、もう 1 回出す」を選んだ。
POST_APPROVAL_QUOTE="非常に細かい修正であとも確認する必要ないので、リンクを追加してくれたら、後はもうこの後すぐ投稿していいよ すぐにとうこうして"
POST_APPROVAL_AT="2026-12-03 21:1x JST（チャット）"
POST_SET_KEY="news-shintoyosu-xmas-free"
# LLM を呼ばない（$0）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; S="$W/scripts"; F="$S/post-via-""playwright.js"; BAK="$F.bak-x570"
ID="x-news-20261203-shintoyosu-xmas-free"; ALTF="$D/.x568-shintoyosu-xmas-free-alts.json"
WB="$S/.publish-shintoyosu-xmas-free-writeback.js"; SHOT="$W/logs/post-disabled-last.png"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x570-wait-post-button-and-retry.md"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(xox[abp]-|sk-ant-|sk-)[A-Za-z0-9_-]{6,}/<伏せ>/g; s/(auth_token=|ct0=)[A-Za-z0-9]+/$1<伏せ>/g'; }
{
echo "# 投稿ボタンを待ってから出し直す（$(date '+%Y-%m-%d %H:%M:%S') JST・\$0）"
echo; echo "## 1. 押せるまで待つ直し"; echo '```'
if grep -q "x570" "$F"; then echo "もう直してある"; else
cp "$F" "$BAK" && echo "控え: $(basename "$BAK")"
"$NODE_BIN" - "$F" <<'JS'
const fs=require("fs");const f=process.argv[2];let t=fs.readFileSync(f,"utf8");
const a='    step = "verify-submittable";\n';
const wait='    // x570: 画像の処理中はボタンが押せない。押せるようになるまで最大 30 秒待つ（2026-12-03 新豊洲で止まった）\n    for (let w570 = 0; w570 < 30; w570++) { const dis = await page.evaluate(() => { const b = document.querySelector(\'[data-testid="tweetButton"]\') || document.querySelector(\'[data-testid="tweetButtonInline"]\'); return !b || b.getAttribute("aria-disabled") === "true"; }).catch(() => true); if (!dis) break; await page.waitForTimeout(1000); }\n';
const b='    if (!submittable.ok) {\n      await page.close(); await browser.close();\n';
const b2='    if (!submittable.ok) {\n      try { await page.screenshot({ path: (process.env.HOME || "/tmp") + "/.openclaw/workspace/logs/post-disabled-last.png" }); } catch (_) {} // x570\n      await page.close(); await browser.close();\n';
const ca=t.split(a).length-1, cb=t.split(b).length-1; console.log("置き換える所: "+ca+" / "+cb);
if(ca!==1||cb<1){console.log("FAIL 1 か所でない。触らない");process.exit(1);}
t=t.replace(a,wait+a); const i=t.indexOf(wait+a); const j=t.indexOf(b,i); t=t.slice(0,j)+b2+t.slice(j+b.length);
fs.writeFileSync(f,t);console.log("OK 書いた");
JS
if [ $? -ne 0 ]; then cp "$BAK" "$F"; echo "控えに戻した"; echo '```'; exit 1; fi
if "$NODE_BIN" --check "$F" 2>&1; then echo "node --check: 通った"; else cp "$BAK" "$F"; echo "**構文が通らない。控えに戻した**"; echo '```'; exit 1; fi
fi
echo '```'
echo; echo "## 2. キューの状態"; echo '```'
ST="$("$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);const e=rows.find(x=>x&&x.id===process.argv[2]);console.log(e?(e.x_tweet_id?"posted "+e.x_tweet_id:"notposted "+e.status):"none")' "$D/post_queue.json" "$ID" 2>&1)"
echo "  $ST"; echo '```'
case "$ST" in posted*) echo "- **もう出ている。何もしない。**"; exit 0;; none) echo "- **キューに無い。止まる。**"; exit 1;; esac
rm -f "$SHOT"
echo; echo "## 3. 出す"; echo '```'
cd "$W" || exit 1
OUTP="$(ALT_TEXTS_FILE="$ALTF" /bin/bash "$S/run-publish.sh" "$ID" 2>&1)"; RC=$?
printf '%s\n' "$OUTP" | tail -n 15 | cut -c1-400
printf '%s' "$OUTP" | "$NODE_BIN" "$WB" "$D/post_queue.json" "$ID" 2>&1
echo "  rc=$RC"
echo '```'
if [ -f "$SHOT" ]; then mkdir -p "$RDIR/x570"; cp "$SHOT" "$RDIR/x570/post-disabled.png"; echo "- **押せないままだった。画面を x570/post-disabled.png に置いた。**"; fi
echo; echo "**LLM を呼んでいない（\$0）。**"
} 2>&1 | clean > "$OUT"
grep -q "t1=[0-9]" "$OUT" && echo "出た / $(basename "$OUT")" || echo "**出ていない。レポートを見ること** / $(basename "$OUT")"
exit 0
