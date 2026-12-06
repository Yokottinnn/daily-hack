#!/bin/bash
# x630（2026-12-07）: 利用者が選んだ「mutual-prune の候補選びを直す」。費用 $0・LLM 不使用。
# 読んだ事実（x628・x629）: 12/4〜12/6 の毎回、外す候補 8 件・2 件のすべてが「フォロー中のボタンが無い（既に外れている可能性）」で飛ばされ、外した件数 0。
#   mutual-prune.js の解除の段は、プロフィールを開いて 1.5 秒待っただけで一度で「無い」と決めている。follow-balance では x591 で、描画前にボタンを探して『未フォロー』と誤認する同じ穴を『待つ→開き直してもう一度待つ』で塞いだ。mutual-prune にはそれが無い。
# 直し: ボタンが無いときに ①最大 9 秒 待って探し直す ②開き直して、もう一度 最大 12 秒 待つ ③それでも無ければ今までどおり飛ばす。押す動作・間隔の決まり・上限・候補の選び方は変えない。
# 試す: launchctl kickstart で 1 回だけ走らせる（解除は通常の上限 2 件・間隔の決まりのまま）。結果は次のタスクで読む。
set -uo pipefail
W="$HOME/.openclaw/workspace"; F="$W/scripts/mutual-prune.js"; UIDN="$(id -u)"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x630-fix-mutual-prune-button.md"
{
echo "# mutual-prune のボタン判定を直す（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo; echo "## 1. スクリプトに待ちと開き直しを足す"; echo '```'
if grep -q 'x630: ボタンが無いとき' "$F" 2>/dev/null; then echo "もう直してある（x630）"; else
cp -p "$F" "$F.bak-x630" && echo "バックアップ: ${F#$HOME/}.bak-x630"
PATCH="$W/scripts/.x630-patch.js"
cat > "$PATCH" <<'PJS'
const fs = require("fs"); const p = process.argv[2]; let s = fs.readFileSync(p, "utf8");
const A1 = "const btn = await page.evaluate(() => {";
const A2 = 'if (!btn) { log("  @" + h + ": フォロー中のボタンが無い（既に外れている可能性）"); continue; }';
const c1 = s.split(A1).length - 1, c2 = s.split(A2).length - 1;
if (c1 !== 1 || c2 !== 1) { console.log("FAIL 置き換えの目印の数が合わない: A1=" + c1 + " A2=" + c2); process.exit(1); }
const NEW2 = [
'if (!btn) {',
'  // x630: ボタンが無いとき。一度で「無い」と決めない（x628: 12/4〜12/6 に候補のすべてが「無い」で飛ばされ 0 件。follow-balance の x591 と同じ穴）',
'  const findBtn = () => page.evaluate(() => {',
'    const bs = Array.from(document.querySelectorAll("button,[role=button]"));',
'    for (const b of bs) { const t = b.getAttribute("data-testid") || ""; if (/-unfollow$|^unfollow/i.test(t)) return { testid: t, text: (b.innerText || "").trim() }; }',
'    for (const b of bs) { const x = (b.innerText || "").trim(); if (/^(フォロー中|Following)$/.test(x)) return { testid: b.getAttribute("data-testid") || "", text: x }; }',
'    return null;',
'  }).catch(() => null);',
'  for (let w = 0; w < 10 && !btn; w++) { await page.waitForTimeout(900); btn = await findBtn(); }',
'  if (!btn) {',
'    await page.reload({ waitUntil: "domcontentloaded", timeout: 30000 }).catch(() => {});',
'    await page.waitForTimeout(3000);',
'    for (let w = 0; w < 12 && !btn; w++) { btn = await findBtn(); if (!btn) await page.waitForTimeout(1000); }',
'  }',
'}',
'if (!btn) { log("  @" + h + ": フォロー中のボタンが無い（開き直しても無い・x630）"); continue; }',
].join("\n");
s = s.replace(A1, "let btn = await page.evaluate(() => {").replace(A2, () => NEW2);
fs.writeFileSync(p + ".x630tmp.js", s);
console.log("OK 置き換えを書いた（一時ファイル）");
PJS
"$NODE_BIN" "$PATCH" "$F" 2>&1
if [ -f "$F.x630tmp.js" ]; then
  if "$NODE_BIN" --check "$F.x630tmp.js" 2>&1; then mv "$F.x630tmp.js" "$F" && echo "置き換えた（構文 OK）"; else echo "**構文エラー。置き換えない**"; rm -f "$F.x630tmp.js"; fi
fi
fi
echo '```'
echo; echo "## 2. 1 回だけ走らせる（解除は上限 2 件・間隔の決まりのまま）"; echo '```'
if grep -q 'x630: ボタンが無いとき' "$F" 2>/dev/null; then
  launchctl kickstart -k "gui/$UIDN/ai.openclaw.mutual-prune" 2>&1 | head -2; echo "  kickstart rc=$?"
  sleep 3; launchctl print "gui/$UIDN/ai.openclaw.mutual-prune" 2>/dev/null | grep -E '^\s+(state|runs) ' | tr -s '\t ' ' '
else echo "直せていないので走らせない"; fi
echo '```'
echo; echo "## 戻すとき"; echo '```bash'
echo "cp -p \"$F.bak-x630\" \"$F\""
echo '```'
echo; echo "**LLM を呼んでいない（\$0／回・\$0／日・\$0／月）。**"
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
