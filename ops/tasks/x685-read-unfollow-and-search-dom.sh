#!/bin/bash
# x685（2026-12-12・読むだけ・$0）: x684 で分かった残り 2 つの原因を読む。(1) follow-balance が「ページが空」「押したが外れていない」になる理由＝プロフィールページの実際の作りと、解除の確認ダイアログ。(2) comment-warmup が「no candidates」になる理由＝候補を探すページ（検索・ホーム）の実際の作り。何も押さない（ダイアログは開くが「キャンセル」で閉じる＝解除しない）。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts"
OUT="$RDIR/x685-unfollow-search-dom.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-260; }
{ echo "# 解除と候補探しの画面（$(date '+%F %T') JST・読むだけ）"; echo
echo "## follow-balance のソース（解除まわり）"; echo '```'
grep -a -n -E "ページが空|押したが外れていない|unfollow|confirmationSheet|waitForSelector|goto\(" "$S/follow-balance.js" | head -40 | red; echo '```'; echo
echo "## comment-warmup が候補を探す場所"; echo '```'
ls "$S" | grep -a -i -E "comment|candidate|warmup" | head; grep -a -n -E "goto\(|search\?|f=live|no candidates|querySelector|\\\$\\\$\(|locator\(" "$S/comment-warmup.js" 2>/dev/null | head -30 | red; echo '```'; echo
} > "$OUT" 2>&1
cat > "$RDIR/.x685.js" <<'JS'
const { chromium } = require(process.env.HOME + "/.openclaw/workspace/node_modules/playwright-core");
(async()=>{
  const b = await chromium.connectOverCDP("http://127.0.0.1:18810");
  const ctx = b.contexts()[0]; const p = await ctx.newPage();
  const out = [];
  const dump = async (label) => {
    const r = await p.evaluate(() => {
      const t = e => (e.innerText||"").replace(/\s+/g," ").trim().slice(0,40);
      const btn = [...document.querySelectorAll("button,[role=button]")].slice(0,40).map(e=>({al:(e.getAttribute("aria-label")||"").slice(0,50),tx:t(e),tid:e.getAttribute("data-testid"),act:e.getAttribute("data-engagement-action")}));
      return { url: location.pathname, title: document.title.slice(0,40), articles: document.querySelectorAll("article").length, tweetTid: document.querySelectorAll('[data-testid=tweet]').length, mainText: (document.querySelector("main")||document.body).innerText.replace(/\s+/g," ").slice(0,200), btn };
    });
    out.push("### "+label, JSON.stringify(r,null,1));
  };
  // 1) following ページから 1 人選ぶ
  await p.goto("https://x.com/heng_ji31590/following",{waitUntil:"domcontentloaded"}); await p.waitForTimeout(5000);
  const h = await p.evaluate(()=>{const e=document.querySelector('div[role=link][data-href^="/"]');return e?e.getAttribute("data-href"):null});
  out.push("選んだハンドル: "+h);
  if (h) {
    await p.goto("https://x.com"+h,{waitUntil:"domcontentloaded"}); await p.waitForTimeout(5000);
    await dump("プロフィール");
    // フォロー中ボタンを押して確認ダイアログを開く（解除はしない）
    const clicked = await p.evaluate(()=>{const b=[...document.querySelectorAll("button")].find(e=>/フォロー中|フォローを解除/.test((e.getAttribute("aria-label")||"")+e.innerText));if(b){b.click();return true}return false});
    out.push("フォロー中ボタンを押した: "+clicked); await p.waitForTimeout(2000);
    const dl = await p.evaluate(()=>{const d=document.querySelector("[role=dialog],[role=alertdialog]");return d?{html:d.outerHTML.slice(0,1500),btn:[...d.querySelectorAll("button")].map(e=>({tx:e.innerText.trim(),al:e.getAttribute("aria-label"),tid:e.getAttribute("data-testid")}))}:null});
    out.push("### 確認ダイアログ", JSON.stringify(dl,null,1));
    await p.keyboard.press("Escape"); await p.waitForTimeout(500);
  }
  // 2) 検索（新しい順）とホーム
  await p.goto("https://x.com/search?q=ポイ活&src=typed_query&f=live",{waitUntil:"domcontentloaded"}); await p.waitForTimeout(6000);
  await dump("検索（新しい順）");
  await p.goto("https://x.com/home",{waitUntil:"domcontentloaded"}); await p.waitForTimeout(5000);
  await dump("ホーム");
  await p.close(); await b.close();
  console.log(out.join("\n"));
})().catch(e=>{console.log("ERR "+e.message)});
JS
{ echo "## 実画面の読み取り"; echo '```'; "$NODE_BIN" "$RDIR/.x685.js" 2>&1 | red; echo '```'; } >> "$OUT"
rm -f "$RDIR/.x685.js"; head -c 300 "$OUT"; exit 0
