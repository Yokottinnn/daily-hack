#!/bin/bash
# x770（2026-12-25・読むだけ・$0）: 福袋まとめに足す服・雑貨・コスメ系の候補を、まとめ記事と公式ページから読む（見出しと価格の行を抜く）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x770-read-fukubukuro-fashion-media.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋 服・雑貨・コスメ（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x770.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const URLS = ['https://premium.gamepedia.jp/shopping/?p=72439','https://www.crank-in.net/trend/report/195813/1','https://www.wwdjapan.com/articles/2570809','https://maquia.hpplus.jp/column/beautynewsflash/124862/','https://www.muji.com/jp/ja/special-feature/fukukan/','https://mitsui-shopping-park.com/mop/kisarazu/special/2612_fukubukuro/','https://www.takashimaya.co.jp/beauty/special/beautyluckybag/','https://www.cosmekitchen-webstore.jp/Page/Lp/luckybag/'];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
for (const u of URLS) {
  const p = await b.contexts()[0].newPage();
  console.log('\n## ' + u);
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(4000);
    const r = await p.evaluate(() => {
      const root = document.querySelector('article') || document.querySelector('main') || document.body;
      const hs = [...root.querySelectorAll('h2,h3,h4')].map(e => e.innerText.trim().replace(/\s+/g,' ').slice(0,70)).filter(Boolean);
      const ls = root.innerText.split('\n').map(s => s.trim()).filter(s => /[0-9,]+円|税込/.test(s) && s.length < 140);
      return { t: document.title.slice(0,80), hs: [...new Set(hs)].slice(0,70), ls: [...new Set(ls)].slice(0,40) };
    });
    console.log('題名: ' + r.t); console.log('見出し ' + r.hs.length); r.hs.forEach(x => console.log('- ' + x));
    console.log('価格の行 ' + r.ls.length); r.ls.forEach(x => console.log('* ' + x));
  } catch (e) { console.log('失敗: ' + String(e).slice(0, 150)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
