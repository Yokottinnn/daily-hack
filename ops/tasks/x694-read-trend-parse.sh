#!/bin/bash
# x694（2026-12-13・読むだけ・$0）: trend-detect.js が候補を 0 件にする理由。ソースの記事の読み取り部分（40〜150 行）と、検索ページ（#ポイ活・新しい順）で実際に読めた値（いいね・返信・投稿時刻）を読む。何も押さない。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts"; OUT="$RDIR/x694-trend-parse.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-230; }
{ echo "# trend-detect の読み取り（$(date '+%F %T') JST・読むだけ）"; echo
echo "## ソース 1〜46 行（定数）"; echo '```'; sed -n 1,46p "$S/trend-detect.js" | grep -a -E "MIN_LIKES|MAX_AGE|HASHTAGS|COMPETITORS|EARLY_EXIT|MAX_PER|MAX_OUTPUT|PER_ITEM|computeScore|ageHours" | red; echo '```'; echo
echo "## ソース 56〜150 行（記事の読み取り）"; echo '```'; sed -n 56,150p "$S/trend-detect.js" | red; echo '```'; echo; } > "$OUT" 2>&1
cat > "$RDIR/.x694.cjs" <<'JS'
const { chromium } = require(process.env.HOME + "/.openclaw/workspace/node_modules/playwright-core");
(async()=>{
  const b = await chromium.connectOverCDP("http://127.0.0.1:18810"); const p = await b.contexts()[0].newPage();
  await p.goto("https://x.com/search?q=%23%E3%83%9D%E3%82%A4%E6%B4%BB&f=live",{waitUntil:"domcontentloaded"}); await p.waitForTimeout(6000);
  const r = await p.evaluate(()=>[...document.querySelectorAll('article[data-testid="tweet"]')].slice(0,5).map(a=>({
    like:(a.querySelector('[data-testid="like"],[data-testid="unlike"]')||{getAttribute:()=>null}).getAttribute("aria-label"),
    reply:(a.querySelector('[data-testid="reply"]')||{getAttribute:()=>null}).getAttribute("aria-label"),
    time:(a.querySelector("time")||{getAttribute:()=>null}).getAttribute("datetime"),
    text:((a.querySelector('[data-testid="tweetText"]')||{}).innerText||"").slice(0,30),
    link:(a.querySelector('a[href*="/status/"]')||{getAttribute:()=>null}).getAttribute("href"),
    social:((a.querySelector('[data-testid="socialContext"]')||{}).textContent||"").slice(0,20)})));
  console.log(JSON.stringify(r,null,1)); await p.close(); await b.close();
})().catch(e=>console.log("ERR "+e.message));
JS
{ echo "## 検索ページで読めた値（先頭 5 件）"; echo '```'; "$NODE_BIN" "$RDIR/.x694.cjs" 2>&1 | red; echo '```'; } >> "$OUT"
rm -f "$RDIR/.x694.cjs"; head -c 300 "$OUT"; exit 0
