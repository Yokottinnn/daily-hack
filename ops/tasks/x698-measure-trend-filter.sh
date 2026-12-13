#!/bin/bash
# x698（2026-12-13・読むだけ・$0）: 返信の候補が 0 件のままの原因を、段階ごとの数で読む。#ポイ活 など 4 つの検索（新しい順）で、読めた投稿の数・<time> がある数・12 時間以内の数・いいね 5 以上の数・両方満たす数を数える（何も押さない）。あわせて x696 の補正が今の Chrome で効いているか（<time> の有無）を読む。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x698-trend-filter.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 候補が出ない段階の数（$(date '+%F %T') JST・読むだけ）"; echo; echo "## shim の版"; echo '```'; grep -c "x696" "$W/lib/x-testid-shim.js"; wc -c < "$W/lib/x-testid-shim.js"; grep -c "x681-shim" "$W/node_modules/playwright-core/lib/client/browserContext.js"; echo '```'; echo; } > "$OUT" 2>&1
cat > "$RDIR/.x698.cjs" <<'JS'
const { chromium } = require(process.env.HOME + "/.openclaw/workspace/node_modules/playwright-core");
(async()=>{
  const b = await chromium.connectOverCDP("http://127.0.0.1:18810"); const p = await b.contexts()[0].newPage();
  for (const tag of ["ポイ活","節約","ポイント","楽天"]) {
    await p.goto("https://x.com/search?q="+encodeURIComponent("#"+tag)+"&f=live",{waitUntil:"domcontentloaded"});
    await p.waitForSelector('article[data-testid="tweet"]',{timeout:4500}).catch(()=>null); await p.waitForTimeout(800);
    for (let i=0;i<2;i++){ await p.evaluate(()=>window.scrollBy(0,1500)); await p.waitForTimeout(400); }
    const r = await p.evaluate(()=>{
      const pn=s=>{const m=(s||"").match(/(\d+(?:,\d+)*)/);return m?parseInt(m[1].replace(/,/g,""),10):0};
      const A=[...document.querySelectorAll('article[data-testid="tweet"]')];
      const rows=A.map(a=>{const t=a.querySelector("time");const ts=t&&t.getAttribute("datetime");const age=ts?(Date.now()-new Date(ts).getTime())/3600000:null;
        return {likes:pn((a.querySelector('[data-testid="like"],[data-testid="unlike"]')||{getAttribute:()=>""}).getAttribute("aria-label")),age,hasText:!!a.querySelector('[data-testid="tweetText"]'),link:!!a.querySelector('a[href*="/status/"]')}});
      return {n:A.length,withTime:rows.filter(x=>x.age!=null).length,within12h:rows.filter(x=>x.age!=null&&x.age<=12).length,likes5:rows.filter(x=>x.likes>=5).length,both:rows.filter(x=>x.age!=null&&x.age<=12&&x.likes>=5&&x.hasText&&x.link).length,maxLikes:Math.max(0,...rows.map(x=>x.likes)),ages:rows.slice(0,6).map(x=>x.age==null?null:Math.round(x.age*10)/10)};
    });
    console.log("#"+tag+" "+JSON.stringify(r));
  }
  await p.close(); await b.close();
})().catch(e=>console.log("ERR "+e.message));
JS
{ echo "## 段階ごとの数"; echo '```'; "$NODE_BIN" "$RDIR/.x698.cjs" 2>&1 | cut -c1-300; echo '```'; } >> "$OUT"
rm -f "$RDIR/.x698.cjs"; head -c 300 "$OUT"; exit 0
