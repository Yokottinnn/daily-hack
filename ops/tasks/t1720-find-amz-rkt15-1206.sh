#!/bin/bash
# **3 店ボタンで「型番の商品が 0 件」と出た Amazon・楽天 15 件の商品ページ（ASIN・商品 URL）を探し直す（t1720・読むだけ・買わない）。**
# 2026-12-06 blog3: 型番や検索語を変えて Amazon・楽天の検索結果の上位 8 件（ASIN／URL・題名・価格）をそのまま出す。題名で型番・容量・色の違いを目で確かめるため。
# ログインが要るページの本文は保存しない（検索結果の題名・価格・URL だけ）。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1720"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-find-amz-rkt15.md"
mkdir -p "$RDIR"
{ echo "# Amazon・楽天 15 件の商品ページ探し（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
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
const Q = [
  ['plaud-note', 'amazon', 'PLAUD NOTE AIボイスレコーダー 64GB', ''],
  ['plaud-note', 'amazon', 'PLAUD NOTE', ''],
  ['delonghi-exam44055b', 'amazon', 'デロンギ リヴェリア EXAM44055B', 'B0HFQZT2GB'],
  ['mitsubishi-mj-m120zx', 'amazon', '三菱電機 MJ-M120ZX', 'B0H69SB3ZV'],
  ['braun-9660cc', 'amazon', 'ブラウン シリーズ9 Pro+ 9660cc', 'B08F7SVPLX'],
  ['kindle-16gb', 'amazon', 'Kindle 16GB 2026年モデル', 'B0G4SL3W21'],
  ['anker-maggo-a1113', 'amazon', 'Anker Nano Power Bank MagGo A1113', 'B0H1G5LYR8'],
  ['anker-zolo-a1688', 'amazon', 'Anker Zolo Power Bank A1688', ''],
  ['moflin-pe-m11', 'amazon', 'カシオ Moflin モフリン PE-M11', ''],
  ['qoobo', 'amazon', 'Qoobo クーボ しっぽ クッション', ''],
  ['sharp-ib-wx903', 'amazon', 'シャープ ドレープフロードライヤー IB-WX903', 'B0HCSMHB84'],
  ['elaice-ek-cr25', 'amazon', 'ELAiCE e-Kairo Carre EK-CR25', 'B0FTFF1X7R'],
  ['elaice-ek-sh25', 'amazon', 'ELAiCE e-Kairo Share EK-SH25', 'B0FTFVGYS4'],
  ['hagoogi-ot-96h', 'amazon', 'HAGOOGI 充電式カイロ OT-96H', ''],
  ['withings-body-smart', 'rakuten', 'Withings Body Smart', ''],
  ['twinbird-cm-d495b', 'rakuten', 'ツインバード 匠バリスタ CM-D495B', ''],
  ['anker-zolo-a1688', 'rakuten', 'Anker Zolo Power Bank 10000mAh A1688', ''],
  ['hagoogi-ot-96h', 'rakuten', 'HAGOOGI 充電式カイロ OT-96H', ''],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
for (const [id, store, kw, asin0] of Q) {
  console.log(`\n## ${id}｜${store}｜検索語: ${kw}${asin0 ? `｜既存 ASIN: ${asin0}` : ''}`);
  if (Date.now() - t0 > 240000) { console.log('時間切れ'); continue; }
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
