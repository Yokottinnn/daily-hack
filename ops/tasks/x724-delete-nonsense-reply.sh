#!/bin/bash
# x724（2026-12-14・$0）: 意味の通らない自動返信 1 件（2132485882188083454）を消す。利用者がダイアログで「この投稿を消すよう Mac に依頼する」を選んだ。自分の返信で、本文に「DAIBAKUSHOW」と「場違い」が入っていることを確かめてから消し、消えたことを見る。違えば消さない。
set -uo pipefail
W="$HOME/.openclaw/workspace"; RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x724-delete-nonsense-reply.md"; PORT="${CDP_PORT:-18810}"
ID="2132485882188083454"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g'; }
{ echo "# 意味の通らない返信を消す（$(date '+%F %T') JST・\$0）"; echo '```'
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止める"; echo '```'; exit 0; }
cat > "$RDIR/.x724.cjs" <<'J'
const { chromium } = require(process.env.PWDIR + "/playwright-core");
(async () => {
  const b = await chromium.connectOverCDP("http://127.0.0.1:" + process.env.PORT);
  const p = await b.contexts()[0].newPage();
  const u = "https://x.com/heng_ji31590/status/" + process.env.ID;
  try {
    await p.goto(u, { waitUntil: "domcontentloaded", timeout: 30000 });
    await p.waitForSelector("article", { timeout: 20000 });
    await p.waitForTimeout(2500);
    const arts = p.locator("article");
    let target = null;
    const n = await arts.count();
    for (let i = 0; i < n; i++) { const t = await arts.nth(i).innerText(); if (t.includes("DAIBAKUSHOW") && t.includes("場違い") && t.includes("@heng_ji31590")) { target = arts.nth(i); break; } }
    console.log("対象の返信が見つかったか: " + !!target + "（articleの数 " + n + "）");
    if (!target) { console.log("違うので消さない"); process.exit(0); }
    await target.locator('[data-testid="caret"]').first().click();
    await p.waitForTimeout(1200);
    const del = p.locator('[role="menuitem"]').filter({ hasText: /削除|Delete/ }).first();
    if (!(await del.count())) { console.log("削除の項目が無い"); process.exit(0); }
    await del.click(); await p.waitForTimeout(1000);
    await p.locator('[data-testid="confirmationSheetConfirm"]').click();
    await p.waitForTimeout(3000);
    await p.goto(u, { waitUntil: "domcontentloaded", timeout: 30000 }); await p.waitForTimeout(4000);
    const gone = !(await p.locator('article [data-testid="tweetText"]').filter({ hasText: "場違い" }).count());
    console.log("消えたか: " + gone);
  } catch (e) { console.log("失敗 " + e.message.slice(0, 160)); }
  await p.close(); process.exit(0);
})();
J
PWDIR="$PWDIR" PORT="$PORT" ID="$ID" "$NODE_BIN" "$RDIR/.x724.cjs" 2>&1 | clean
rm -f "$RDIR/.x724.cjs"; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
