#!/bin/bash
# x791（2026-12-30・読むだけ・$0）: ららぽーと豊洲の初売り・福袋・年始セールの目玉商品（元値→値引き後の価格）を公式（三井ショッピングパーク）から読む。3 枚目の画像の材料。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x791-read-lalaport-hatsuuri.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR/lalaport-img"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# ららぽーと豊洲 初売り（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x791.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module'; import fs from 'node:fs';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const urls = ['https://mitsui-shopping-park.com/lalaport/toyosu/info/3680958.html'];
const p0 = await ctx.newPage();
for (const q of ['ららぽーと豊洲 初売り 2027 福袋', 'ららぽーと豊洲 新春 セール 2027 目玉']) {
  try { await p0.goto('https://www.bing.com/search?q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 25000 }); await p0.waitForTimeout(2200);
    const ls = await p0.evaluate(() => [...document.querySelectorAll('li.b_algo h2 a')].map(a => [a.innerText.trim().slice(0, 60), a.href]));
    console.log('## 検索「' + q + '」'); ls.slice(0, 8).forEach(l => console.log('- ' + l[0] + ' | ' + l[1].slice(0, 130)));
    for (const [t, u] of ls) if (/mitsui-shopping-park\.com\/lalaport\/toyosu/.test(u) && !urls.includes(u)) urls.push(u);
  } catch (e) { console.log('検索失敗'); }
}
await p0.close().catch(() => {});
let k = 0;
for (const u of urls.slice(0, 5)) {
  const p = await ctx.newPage(); console.log('\n## ' + u.slice(0, 140));
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(3000);
    const r = await p.evaluate(() => ({ t: document.title, lines: document.body.innerText.split('\n').map(s => s.trim()).filter(s => s.length >= 3 && s.length < 140), imgs: [...document.querySelectorAll('main img, article img, .info img, img')].map(i => i.currentSrc || i.src).filter(s => /^https?:/.test(s) && !/icon|logo|banner|sprite|\.svg/.test(s)).slice(0, 12) }));
    console.log('題名: ' + r.t);
    const KEY = /円|OFF|%|％|福袋|初売り|セール|限定|先着|1月|特典|プレゼント/;
    [...new Set(r.lines.filter(l => KEY.test(l)))].slice(0, 40).forEach(l => console.log('- ' + l));
    for (const src of [...new Set(r.imgs)].slice(0, 6)) {
      try { const rr = await p.request.get(src, { timeout: 15000 }); const buf = await rr.body(); if (buf.length < 15000 || buf.length > 700000) continue;
        const ext = /png/i.test(rr.headers()['content-type'] || '') ? 'png' : 'jpg'; k++; const f = `${process.env.IMG_DIR}/lp${k}.${ext}`; fs.writeFileSync(f, buf); console.log(`  画像保存 lp${k}.${ext} (${buf.length}) ${src.slice(0, 110)}`); } catch (e) {}
    }
  } catch (e) { console.log('失敗: ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG_DIR="$RDIR/lalaport-img" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
