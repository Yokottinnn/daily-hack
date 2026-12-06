#!/bin/bash
# **既存の ASIN の商品ページを開き、題名・価格・在庫の文言を出す（t1730・読むだけ・買わない）。**
# 2026-12-06 blog3: t1720 の検索結果に出なかった ASIN（ブラウン・Kindle・Anker A1113）と、今日入れた 4 件の ASIN が正しい商品か、題名で確かめる。あわせて、見つからなかった数件を別の検索語で探す。
# ログインが要るページの本文は保存しない（検索結果の題名・価格・URL だけ）。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1730"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-verify-asin-1206.md"
mkdir -p "$RDIR"
{ echo "# Amazon の商品ページを ASIN で開いて題名・価格を確かめる（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-amz-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
// [id, 店, 検索語, 既存の ASIN]
const ASINS = [
  ['braun-9660cc', 'B08F7SVPLX'], ['kindle-16gb', 'B0G4SL3W21'], ['anker-maggo-a1113', 'B0H1G5LYR8'],
  ['plaud-note(今日入れた)', 'B0D1XZWHD6'], ['anker-zolo-a1688(今日入れた)', 'B0DRFR2YT3'], ['qoobo(今日入れた)', 'B07H96X7PT'], ['sharp-ib-wx903(今日入れた)', 'B0HCT7Z7TY'],
  ['elaice-ek-cr25', 'B0FTFF1X7R'], ['elaice-ek-sh25', 'B0FTFVGYS4'],
];
const Q = [
  ['moflin', 'amazon', 'Moflin カシオ', ''],
  ['elaice', 'amazon', 'ELAiCE e-Kairo', ''],
  ['hagoogi-ot-96h', 'amazon', 'HAGOOGI OT-96H', ''],
  ['kindle-2026', 'amazon', 'Kindle 第12世代 2026', ''],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();

for (const [id, asin] of ASINS) {
  console.log(`\n## ${id}｜ASIN: ${asin}`);
  if (Date.now() - t0 > 150000) { console.log('時間切れ'); continue; }
  try {
    const r = await pg.goto(`https://www.amazon.co.jp/dp/${asin}`, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => ({ t: ((document.querySelector('#productTitle') || {}).innerText || '').trim().slice(0, 140), p: ((document.querySelector('.a-price .a-offscreen') || {}).textContent || '').trim(), a: ((document.querySelector('#availability') || {}).innerText || '').trim().slice(0, 60), title: document.title.slice(0, 80) }));
    console.log(`HTTP ${r ? r.status() : '?'}｜題名: ${info.t || '（商品ページの題名が取れない）'}｜価格: ${info.p || '—'}｜在庫: ${info.a || '—'}｜ページ題名: ${info.title}`);
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
for (const [id, store, kw, asin0] of Q) {
  console.log(`\n## ${id}｜${store}｜検索語: ${kw}${asin0 ? `｜既存 ASIN: ${asin0}` : ''}`);
  if (Date.now() - t0 > 250000) { console.log('時間切れ'); continue; }
  try {
    const url = store === 'amazon' ? `https://www.amazon.co.jp/s?k=${encodeURIComponent(kw)}` : `https://search.rakuten.co.jp/search/mall/${encodeURIComponent(kw)}/`;
    await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(3000);
    const rows = await pg.evaluate((store) => {
      const out = [];
      if (store === 'amazon') {
        for (const e of document.querySelectorAll('[data-component-type="s-search-result"][data-asin]')) {
          const asin = e.getAttribute('data-asin'); if (!asin) continue;
          out.push({ id: asin, title: ((e.querySelector('h2') || {}).innerText || '').trim().slice(0, 130), price: ((e.querySelector('.a-price .a-offscreen') || {}).textContent || '').trim(), pr: /スポンサー|Sponsored/.test(e.innerText) });
        }
      } else {
        const seen = new Set();
        for (const e of document.querySelectorAll('.searchresultitem, [class*="searchresultitem"]')) {
          const a = [...e.querySelectorAll('a[href]')].find((x) => /^https:\/\/item\.rakuten\.co\.jp\/[^/]+\/[^/?#]+\/?/.test(x.href));
          if (!a) continue;
          const u = a.href.match(/^https:\/\/item\.rakuten\.co\.jp\/[^/]+\/[^/?#]+\/?/)[0];
          if (seen.has(u)) continue; seen.add(u);
          const title = (a.getAttribute('title') || a.innerText || '').trim() || (e.innerText || '').split('\n').sort((x, z) => z.length - x.length)[0];
          out.push({ id: u, title: title.slice(0, 130), price: ((e.querySelector('[class*="price"]') || {}).innerText || '').split('\n')[0].trim(), pr: /^\s*\[PR\]/.test(e.innerText) });
        }
      }
      return out;
    }, store);
    console.log(`結果 ${rows.length} 件（ページ題名: ${(await pg.title()).slice(0, 60)}）${asin0 ? `｜既存 ASIN が結果に${rows.some((r) => r.id === asin0) ? '**ある**' : '**無い**'}` : ''}`);
    for (const r of rows.slice(0, 8)) console.log(`- ${r.id}｜${r.price || '—'}${r.pr ? '｜広告枠' : ''}｜${r.title}`);
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
await pg.close().catch(() => {});
process.exit(0);
JSEOF
run_limited() {
  local lim="$1"; shift
  "$@" &
  local pid=$! t0; t0=$(date +%s)
  while kill -0 "$pid" 2>/dev/null; do
    [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }
    sleep 2
  done
  wait "$pid" 2>/dev/null
}
run_limited 280 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
