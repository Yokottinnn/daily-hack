#!/bin/bash
# x768（2026-12-25・読むだけ・$0）: 福袋まとめに「ショッピングセンター・百貨店系のブランド（服・雑貨・コスメ・子ども服・玩具）」が無いという指摘への調査。まとめページ 3 本の見出しとリンクを読む。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x768-read-fukubukuro-fashion-roundups.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋まとめページ（ファッション・雑貨・コスメ）$(date '+%F %T') JST・読むだけ" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x768.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const urls = ['https://www.oricon.co.jp/special/76802/','https://jp.trip.com/blog/fukubukuro/','https://macaro-ni.jp/178912?page=4','https://www.takashimaya.co.jp/shopping/special/fukubukuro/'];
for (const u of urls) {
  const p = await b.contexts()[0].newPage();
  console.log('\n## ' + u);
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await p.waitForTimeout(5000);
    const r = await p.evaluate(() => {
      const hs = [...document.querySelectorAll('h2,h3,h4')].map(e => e.innerText.trim().replace(/\s+/g,' ').slice(0,60)).filter(Boolean);
      const ls = [...document.querySelectorAll('a')].filter(a => /公式|予約|詳細|福袋/.test(a.innerText) && a.href && !/macaro-ni|oricon|trip\.com|takashimaya\.co\.jp\/shopping/.test(a.href)).map(a => a.innerText.trim().slice(0,30) + ' | ' + a.href.slice(0,160));
      return { hs: [...new Set(hs)].slice(0,150), ls: [...new Set(ls)].slice(0,80) };
    });
    console.log('見出し ' + r.hs.length); r.hs.forEach(x => console.log('- ' + x));
    console.log('リンク ' + r.ls.length); r.ls.forEach(x => console.log('* ' + x));
  } catch (e) { console.log('失敗: ' + String(e).slice(0, 150)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
