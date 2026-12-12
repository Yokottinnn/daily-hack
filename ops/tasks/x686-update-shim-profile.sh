#!/bin/bash
# x686（2026-12-12・$0）: x685 で分かった解除の詰まり（プロフィールページに *-unfollow と UserName の目印が無い）を直した目印の文（ops/data/x-testid-shim.js）を Mac の workspace/lib に置き直し、プロフィールページで目印が付くかを読むだけで確かめる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x686-update-shim-profile.md"; mkdir -p "$RDIR" "$W/lib"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
echo "# 目印の文の更新（$(date '+%F %T') JST）" > "$OUT"; echo '```' >> "$OUT"
git -C "$REPO" fetch -q origin main 2>/dev/null || true
git -C "$REPO" show origin/main:ops/data/x-testid-shim.js > "$RDIR/.x686-shim.js" 2>/dev/null
if [ -s "$RDIR/.x686-shim.js" ] && "$NODE_BIN" --check "$RDIR/.x686-shim.js" >> "$OUT" 2>&1; then cp "$W/lib/x-testid-shim.js" "$W/lib/x-testid-shim.js.bak-x686" 2>/dev/null; cp "$RDIR/.x686-shim.js" "$W/lib/x-testid-shim.js"; echo "置いた（$(wc -c < "$W/lib/x-testid-shim.js") バイト）" >> "$OUT"; else echo "構文エラーか取得失敗。置かない" >> "$OUT"; fi
rm -f "$RDIR/.x686-shim.js"; echo '```' >> "$OUT"
cat > "$RDIR/.x686.cjs" <<'JS'
const { chromium } = require(process.env.HOME + "/.openclaw/workspace/node_modules/playwright-core");
(async()=>{
  const b = await chromium.connectOverCDP("http://127.0.0.1:" + (process.env.CDP_PORT||"18810"));
  const p = await b.contexts()[0].newPage();
  await p.goto("https://x.com/heng_ji31590/following",{waitUntil:"domcontentloaded"}); await p.waitForTimeout(5000);
  const hs = await p.evaluate(()=>[...document.querySelectorAll('div[role=link][data-href^="/"]')].slice(0,3).map(e=>e.getAttribute("data-href")));
  for (const h of hs) {
    await p.goto("https://x.com"+h,{waitUntil:"domcontentloaded"}); await p.waitForTimeout(4500);
    const r = await p.evaluate(()=>({unf:document.querySelectorAll('[data-testid$="-unfollow"]').length, fol:document.querySelectorAll('[data-testid$="-follow"]').length, userName:document.querySelectorAll('[data-testid="UserName"]').length}));
    console.log("プロフィール 1 件: " + JSON.stringify(r));
    const ok = await p.waitForSelector('[data-testid="UserName"], [data-testid="emptyState"]',{timeout:8000}).then(()=>true).catch(()=>false);
    console.log("  旧スクリプトの待ち条件（UserName か emptyState）: " + (ok?"通る":"通らない"));
  }
  await p.close(); await b.close();
})().catch(e=>console.log("ERR "+e.message));
JS
{ echo; echo "## プロフィールページの確認（読むだけ）"; echo '```'; "$NODE_BIN" "$RDIR/.x686.cjs" 2>&1; echo '```'; } >> "$OUT"
rm -f "$RDIR/.x686.cjs"; head -c 300 "$OUT"; exit 0
