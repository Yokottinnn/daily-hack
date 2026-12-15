#!/bin/bash
# x727（2026-12-14・$0）: x726 の続き（「…」メニューの「削除」までは押せたが、確認のボタン confirmationSheetConfirm が見つからなかった）。①削除: 「…」メニューのボタンの目印が変わっていて押せなかった（caret が無い）ので、aria-label（もっと見る・More）・role=button の中から探し、見つからなければ article 内のボタンの一覧を出して止まる。自分の返信（DAIBAKUSHOW と 場違い が入る）だけを消す。②incoming-reply-watcher が bootout 後もまだ載っているので、bootout をもう一度打ち、launchctl remove も試し、print で確かめる（plist は x725 で .disabled にしてある）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x727-delete-reply-confirm.md"; PORT="${CDP_PORT:-18810}"; U="$(id -u)"
ID="2132485882188083454"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g'; }
{ echo "# 返信の削除（確認のボタンを探して押す）（$(date '+%F %T') JST・\$0）"; echo
echo "## ① 返信の削除"; echo '```'
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止める"; echo '```'; } 
cat > "$RDIR/.x727.cjs" <<'J'
const { chromium } = require(process.env.PWDIR + "/playwright-core");
(async () => {
  const b = await chromium.connectOverCDP("http://127.0.0.1:" + process.env.PORT);
  const p = await b.contexts()[0].newPage();
  const u = "https://x.com/heng_ji31590/status/" + process.env.ID;
  try {
    await p.goto(u, { waitUntil: "domcontentloaded", timeout: 30000 });
    await p.waitForSelector("article", { timeout: 20000 });
    await p.waitForTimeout(3000);
    const arts = p.locator("article"); const n = await arts.count(); let target = null;
    for (let i = 0; i < n; i++) { const t = await arts.nth(i).innerText(); if (t.includes("DAIBAKUSHOW") && t.includes("場違い")) { target = arts.nth(i); break; } }
    console.log("対象の返信: " + !!target + "（article " + n + "）");
    if (!target) { console.log("見つからないので消さない"); process.exit(0); }
    const sels = ['[data-testid="caret"]', '[aria-label="もっと見る"]', '[aria-label="More"]', 'button[aria-haspopup="menu"]', '[role="button"][aria-haspopup="menu"]'];
    let btn = null, used = "";
    for (const s of sels) { const l = target.locator(s); if (await l.count()) { btn = l.first(); used = s; break; } }
    if (!btn) {
      const info = await target.evaluate(a => Array.from(a.querySelectorAll('button,[role=button]')).slice(0, 25).map(e => (e.getAttribute('data-testid') || '') + '|' + (e.getAttribute('aria-label') || '') + '|' + (e.getAttribute('aria-haspopup') || '')));
      console.log("…メニューのボタンが見つからない。article 内のボタン: " + JSON.stringify(info)); process.exit(0);
    }
    console.log("押すボタン: " + used);
    await btn.click(); await p.waitForTimeout(1500);
    const items = await p.locator('[role="menuitem"]').allInnerTexts(); console.log("メニューの項目: " + JSON.stringify(items).slice(0, 200));
    const del = p.locator('[role="menuitem"]').filter({ hasText: /削除|Delete/ }).first();
    if (!(await del.count())) { console.log("削除の項目が無い"); process.exit(0); }
    await del.click(); await p.waitForTimeout(1200);
    let cf = p.locator('[data-testid="confirmationSheetConfirm"]');
    if (!(await cf.count())) { cf = p.locator('[role="alertdialog"] button, [role="dialog"] button').filter({ hasText: /^(削除|Delete)$/ }); }
    if (!(await cf.count())) { const info = await p.evaluate(() => Array.from(document.querySelectorAll('[role=alertdialog],[role=dialog],[data-testid=sheetDialog]')).map(d => d.getAttribute('role') + '>' + Array.from(d.querySelectorAll('button,[role=button]')).map(e => (e.getAttribute('data-testid') || '') + '|' + (e.innerText || '').slice(0, 12)).join(','))); console.log("確認のボタンが無い。画面の中のダイアログ: " + JSON.stringify(info).slice(0, 400)); process.exit(0); }
    await cf.first().click(); await p.waitForTimeout(3000);
    await p.goto(u, { waitUntil: "domcontentloaded", timeout: 30000 }); await p.waitForTimeout(4000);
    const gone = !(await p.locator('article [data-testid="tweetText"]').filter({ hasText: "場違い" }).count());
    console.log("消えたか: " + gone);
  } catch (e) { console.log("失敗 " + e.message.slice(0, 200)); }
  await p.close(); process.exit(0);
})();
J
[ -n "$PWDIR" ] && PWDIR="$PWDIR" PORT="$PORT" ID="$ID" "$NODE_BIN" "$RDIR/.x727.cjs" 2>&1 | clean
rm -f "$RDIR/.x727.cjs"; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
