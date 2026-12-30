#!/bin/bash
# x794（2026-12-30・読むだけ・$0）: ららぽーと豊洲の福袋を漏れなく調べる①。「2027年福袋販売のご案内」の本文を全部と、ショップニュースの一覧（福袋・初売り・セール・新春の題名と日付・リンク）を読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x794-read-toyosu-fukubukuro-all.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# ららぽーと豊洲 福袋（①本文と一覧・$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x794.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const p = await ctx.newPage();
try {
  await p.goto('https://mitsui-shopping-park.com/lalaport/toyosu/shopnews/3732716.html', { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(3500);
  const r = await p.evaluate(() => { const m = document.querySelector('main') || document.body; return { t: document.title, text: m.innerText.split('\n').map(s => s.trim()).filter(Boolean), alts: [...m.querySelectorAll('img')].map(i => i.alt).filter(Boolean), links: [...m.querySelectorAll('a')].map(a => a.innerText.trim().slice(0, 40) + ' | ' + a.href.slice(0, 120)).filter(s => /shopnews|shopguide/.test(s)).slice(0, 80) }; });
  console.log('## 福袋のご案内 全文（' + r.t + '）'); r.text.slice(0, 220).forEach(l => console.log(l.slice(0, 200)));
  console.log('\n## 画像の alt'); r.alts.slice(0, 40).forEach(a => console.log('- ' + a.slice(0, 100)));
  console.log('\n## 本文中のリンク'); r.links.forEach(l => console.log('- ' + l));
} catch (e) { console.log('失敗: ' + String(e).slice(0, 120)); }
const seen = new Map();
for (const u of ['https://mitsui-shopping-park.com/lalaport/toyosu/shopnews/', 'https://mitsui-shopping-park.com/lalaport/toyosu/shopnews/?page=2', 'https://mitsui-shopping-park.com/lalaport/toyosu/shopnews/?page=3', 'https://mitsui-shopping-park.com/lalaport/toyosu/shopnews/?page=4', 'https://mitsui-shopping-park.com/lalaport/toyosu/shopnews/?page=5']) {
  try { await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(2500);
    for (let i = 0; i < 3; i++) { await p.evaluate(() => window.scrollTo(0, document.body.scrollHeight)); await p.waitForTimeout(800); }
    const ls = await p.evaluate(() => [...document.querySelectorAll('a')].filter(a => /shopnews\/[0-9]+/.test(a.href)).map(a => [a.innerText.trim().replace(/\s+/g, ' ').slice(0, 90), a.href.split('?')[0]]));
    let n = 0; for (const [t, h] of ls) if (!seen.has(h)) { seen.set(h, t); n++; }
    console.log('一覧 ' + u.split('toyosu/')[1] + ' → 新しく ' + n + ' 件');
  } catch (e) { console.log('一覧失敗 ' + u.slice(-12)); }
}
console.log('\n## ショップニュース（全 ' + seen.size + ' 件）');
for (const [h, t] of seen) console.log((/福袋|ハッピー|初売り|セール|SALE|新春|お年玉|バーゲン|限定/i.test(t) ? '★ ' : '  ') + t + ' | ' + h);
await p.close().catch(() => {}); await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
