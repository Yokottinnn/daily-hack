#!/bin/bash
# x795（2026-12-30・読むだけ・$0）: ららぽーと豊洲の初売り・福袋・年始セールの目玉商品（元値→値引き後の価格）を公式（三井ショッピングパーク）から読む。3 枚目の画像の材料。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x795-read-toyosu-fukubukuro-pages.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR/toyosu-fuku-img"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# ららぽーと豊洲 初売り（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x795.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module'; import fs from 'node:fs';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const IDS = ['3727028', '3726907', '3726948', '3731886', '3727445', '3718834', '3731641', '3719200', '3733594', '3724686', '3711235', '3727411', '3715828', '3724717', '3722787', '3720340'];
let k = 0;
for (const id of IDS) {
  const p = await ctx.newPage(); const u = 'https://mitsui-shopping-park.com/lalaport/toyosu/shopnews/' + id + '.html';
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(2500);
    console.log('\n## ' + id);
    const r = await p.evaluate(() => { const m = document.querySelector('main') || document.body; const lines = m.innerText.split('\n').map(s => s.trim()).filter(Boolean); const cut = lines.findIndex(l => /^OTHER PHOTO|^ショップインフォメーション/.test(l)); return { t: document.title, lines: (cut > 0 ? lines.slice(0, cut) : lines).slice(0, 60), shop: (m.querySelector('.shopName, h2, .shop-name') || {}).innerText || '', imgs: [...m.querySelectorAll('img')].map(i => i.currentSrc || i.src).filter(s => /^https?:/.test(s) && /shopnews\/[0-9]+\/image/.test(s)).slice(0, 4) }; });
    console.log('題名: ' + r.t); r.lines.forEach(l => console.log(l.slice(0, 160)));
    for (const src of [...new Set(r.imgs)].slice(0, 2)) {
      try { const rr = await p.request.get(src, { timeout: 15000 }); const buf = await rr.body(); if (buf.length < 8000 || buf.length > 800000) { console.log('  画像 見送り ' + buf.length); continue; }
        const ext = /png/i.test(rr.headers()['content-type'] || '') ? 'png' : 'jpg'; k++; const f = `${process.env.IMG_DIR}/tf${id}-${k}.${ext}`; fs.writeFileSync(f, buf); console.log(`  画像保存 tf${id}-${k}.${ext} (${buf.length})`); } catch (e) {}
    }
  } catch (e) { console.log('失敗 ' + id + ': ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG_DIR="$RDIR/toyosu-fuku-img" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
