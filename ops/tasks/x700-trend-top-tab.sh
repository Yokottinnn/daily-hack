#!/bin/bash
# x700（2026-12-13）: 返信の候補探し（trend-detect.js）を、検索の「最新」（f=live）から「話題」（f=top）に変える。利用者がダイアログで選んだ（「検索を『話題』欄に変えて、伸びている投稿へ返す」）。先に読むだけで確かめる: 話題の欄でいいね 5 以上かつ 12 時間以内の投稿が 1 件以上出るときだけ、trend-detect.js の該当 1 行を書き換える（元は .bak-x700 に残す）。出なければ書き換えない。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; S="$W/scripts/trend-detect.js"; OUT="$RDIR/x700-trend-top-tab.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
cat > "$RDIR/.x700.cjs" <<'JS'
const { chromium } = require(process.env.HOME + "/.openclaw/workspace/node_modules/playwright-core");
(async()=>{
  const b = await chromium.connectOverCDP("http://127.0.0.1:18810"); const p = await b.contexts()[0].newPage(); let total=0;
  for (const tag of ["ポイ活","節約","ポイント","楽天"]) {
    await p.goto("https://x.com/search?q="+encodeURIComponent("#"+tag)+"&f=top",{waitUntil:"domcontentloaded"});
    await p.waitForSelector('article[data-testid="tweet"]',{timeout:6000}).catch(()=>null); await p.waitForTimeout(800);
    for (let i=0;i<2;i++){ await p.evaluate(()=>window.scrollBy(0,1500)); await p.waitForTimeout(400); }
    const r = await p.evaluate(()=>{ const pn=s=>{const m=(s||"").match(/(\d+(?:,\d+)*)/);return m?parseInt(m[1].replace(/,/g,""),10):0};
      const rows=[...document.querySelectorAll('article[data-testid="tweet"]')].map(a=>{const t=a.querySelector("time");const ts=t&&t.getAttribute("datetime");return {likes:pn((a.querySelector('[data-testid="like"],[data-testid="unlike"]')||{getAttribute:()=>""}).getAttribute("aria-label")),age:ts?(Date.now()-new Date(ts).getTime())/3600000:null}});
      return {n:rows.length,within12h:rows.filter(x=>x.age!=null&&x.age<=12).length,likes5:rows.filter(x=>x.likes>=5).length,both:rows.filter(x=>x.age!=null&&x.age<=12&&x.likes>=5).length,maxLikes:Math.max(0,...rows.map(x=>x.likes))}});
    total+=r.both; console.log("#"+tag+" "+JSON.stringify(r));
  }
  console.log("TOTAL_BOTH="+total); await p.close(); await b.close();
})().catch(e=>console.log("ERR "+e.message));
JS
{ echo "# 話題の欄で候補が出るか（$(date '+%F %T') JST）"; echo '```'; "$NODE_BIN" "$RDIR/.x700.cjs" 2>&1 | cut -c1-260 | tee "$RDIR/.x700.res"; echo '```'; } > "$OUT" 2>&1
rm -f "$RDIR/.x700.cjs"
TB="$(grep -a -o 'TOTAL_BOTH=[0-9]*' "$RDIR/.x700.res" | head -1 | cut -d= -f2)"; rm -f "$RDIR/.x700.res"
{ echo; echo "## trend-detect.js の書き換え"; echo '```'
if [ -n "${TB:-}" ] && [ "$TB" -ge 1 ]; then
  cp "$S" "$S.bak-x700"
  "$NODE_BIN" -e 'const fs=require("fs");const p=process.argv[1];let s=fs.readFileSync(p,"utf8");const a="&f=live`;\n  await page.goto(url, { waitUntil: \"domcontentloaded\", timeout: 10000 });\n  return scrapeTimelinePage(page, `hashtag:";if(s.split(a).length!==2){console.log("該当の行が 1 か所に決まらない。変えない");process.exit(0);}s=s.replace(a,"&f=top`;\n  await page.goto(url, { waitUntil: \"domcontentloaded\", timeout: 10000 });\n  return scrapeTimelinePage(page, `hashtag:");fs.writeFileSync(p+".chk.js",s);console.log("書き換え案を作った");' "$S" 2>&1
  if [ -f "$S.chk.js" ] && "$NODE_BIN" --check "$S.chk.js" 2>&1; then mv "$S.chk.js" "$S"; echo "書き換えた（f=live → f=top）。元は $S.bak-x700"; else rm -f "$S.chk.js"; echo "構文が通らない。変えない"; fi
  grep -n "f=top\|f=live" "$S" | head -3
else echo "話題の欄でも条件に合う投稿が 0 件（TOTAL_BOTH=${TB:-不明}）。変えない"; fi
echo '```'; } >> "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
