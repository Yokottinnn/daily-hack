#!/bin/bash
# x773（2026-12-25・読むだけ・$0）: 福袋まとめ（服・雑貨・コスメ）のx772 の候補の先頭を開き、題名・値段の行・代表画像を取る。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x773-read-fukubukuro-official-img.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR/fukubukuro-img"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋 公式ページ候補（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x773.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const NAMES = ['ディズニーストア','ikka イッカ','サマンサベガ','イッタラ iittala','ムーミン','Biople ビープル','ウェッジウッド','コムサイズム'];
const MEDIA = /gamepedia|macaro-ni|oricon|impress\.co|wwdjapan|zozo|yahoo|amazon|google|youtube|twitter|x\.com|instagram|note\.com|ameblo|livedoor|prtimes|trip\.com|travelbook|matsunosuke|iko-yo|tokubai|maquia/;
import fs from 'node:fs';
const KEY = /福袋|ハッピーバッグ|ラッキー|[0-9,]+円|予約|販売|受付|抽選|中身|内容|入り/;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
for (const n of NAMES) {
  const p = await b.contexts()[0].newPage();
  console.log('\n## ' + n);
  try {
    await p.goto('https://www.bing.com/search?q=' + encodeURIComponent(n + ' 福袋 2027 公式'), { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(2500);
    const ls = await p.evaluate(() => [...document.querySelectorAll('li.b_algo h2 a')].map(a => [a.innerText.trim().slice(0,50), a.href]));
    const first = ls.find(l => /公式|福袋/.test(l[0]) && !MEDIA.test(l[0]));
    if (!first) { console.log('候補なし'); continue; }
    await p.goto(first[1], { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(3500);
    const info = await p.evaluate(() => ({ u: location.href, t: document.title, og: (document.querySelector('meta[property="og:image"]') || {}).content || '', lines: (document.querySelector('main') || document.body).innerText.split('\n').map(s => s.trim()) }));
    console.log('- ' + info.u.slice(0,160)); console.log('- 題名: ' + info.t.slice(0,80));
    [...new Set(info.lines.filter(l => KEY.test(l) && l.length >= 5 && l.length < 130))].slice(0, 12).forEach(l => console.log('  - ' + l));
    if (info.og) { const og = new URL(info.og, info.u).href; console.log('- 代表画像: ' + og);
      try { const r = await p.request.get(og, { timeout: 15000 }); const buf = await r.body(); const ext = /png/i.test(r.headers()['content-type'] || '') ? 'png' : 'jpg';
        if (buf.length > 3000 && buf.length <= 600000) { const f = `${process.env.IMG_DIR}/${n.split(' ')[0]}.${ext}`; fs.writeFileSync(f, buf); console.log('- 保存: ' + f.split('/').pop() + ' (' + buf.length + ' bytes)'); } else console.log('- 保存しない ' + buf.length);
      } catch (e) { console.log('- 画像失敗'); } }
  } catch (e) { console.log('失敗: ' + String(e).slice(0, 120)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG_DIR="$RDIR/fukubukuro-img" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
