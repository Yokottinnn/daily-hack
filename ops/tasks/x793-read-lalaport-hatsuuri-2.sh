#!/bin/bash
# x793（2026-12-30・読むだけ・$0）: ららぽーと豊洲の初売り・福袋・年始セールの目玉商品（元値→値引き後の価格）を公式（三井ショッピングパーク）から読む。3 枚目の画像の材料。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x793-read-lalaport-hatsuuri-2.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR/lalaport-img"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# ららぽーと豊洲 初売り（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x793.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module'; import fs from 'node:fs';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const urls = [];
const p0 = await ctx.newPage();
const TITLE = /福袋|バーゲン|初売り|イベント|セール|ららぽーと/;
for (const q of ['2027年福袋販売のご案内 アーバンドック ららぽーと豊洲', '2027年 福袋 2026/12/26 アーバンドック ららぽーと豊洲', '全国ららぽーと 新春セール ららぽーとバーゲン 2027 最大90%']) {
  try { await p0.goto('https://www.bing.com/search?q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 25000 }); await p0.waitForTimeout(2200);
    const ls = await p0.evaluate(() => [...document.querySelectorAll('li.b_algo h2 a')].map(a => [a.innerText.trim().slice(0, 70), a.href]));
    console.log('## 検索「' + q + '」');
    for (const [t, u] of ls.slice(0, 6)) { console.log('- ' + t); if (TITLE.test(t) && /ららぽーと|アーバンドック/.test(t)) urls.push([t, u]); }
  } catch (e) { console.log('検索失敗'); }
}
await p0.close().catch(() => {});
let k = 0; const seen = new Set();
for (const [t, u] of urls.slice(0, 7)) {
  const p = await ctx.newPage();
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(3000);
    const cur = p.url(); if (!/mitsui-shopping-park\.com/.test(cur) || seen.has(cur)) { await p.close(); continue; } seen.add(cur);
    console.log('\n## ' + cur.slice(0, 140));
    const r = await p.evaluate(() => ({ t: document.title, lines: document.body.innerText.split('\n').map(s => s.trim()).filter(s => s.length >= 3 && s.length < 150), imgs: [...document.querySelectorAll('img')].map(i => i.currentSrc || i.src).filter(s => /^https?:/.test(s) && /mitsui-shopping-park\.com/.test(s) && !/icon|logo|banner|sprite|\.svg/.test(s)).slice(0, 12) }));
    console.log('題名: ' + r.t);
    const KEY = /円|OFF|%|％|福袋|初売り|セール|バーゲン|限定|先着|特典|プレゼント|予約|受取/;
    [...new Set(r.lines.filter(l => KEY.test(l)))].slice(0, 50).forEach(l => console.log('- ' + l));
    for (const src of [...new Set(r.imgs)].slice(0, 6)) {
      try { const rr = await p.request.get(src, { timeout: 15000 }); const buf = await rr.body(); if (buf.length < 15000 || buf.length > 800000) continue;
        const ext = /png/i.test(rr.headers()['content-type'] || '') ? 'png' : 'jpg'; k++; const f = `${process.env.IMG_DIR}/lq${k}.${ext}`; fs.writeFileSync(f, buf); console.log(`  画像保存 lq${k}.${ext} (${buf.length}) ${src.slice(0, 110)}`); } catch (e) {}
    }
  } catch (e) { console.log('失敗: ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG_DIR="$RDIR/lalaport-img" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
