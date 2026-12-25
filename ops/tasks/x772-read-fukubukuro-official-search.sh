#!/bin/bash
# x772（2026-12-25・読むだけ・$0）: 福袋まとめ（服・雑貨・コスメ）の公式ページの候補を、検索結果から探す。まとめ記事・通販モールを除いた上位リンクを出すだけ。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x772-read-fukubukuro-official-search.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋 公式ページ候補（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x772.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const NAMES = ['ディズニーストア','コムサイズム COMME CA ISM','ikka イッカ','サマンサタバサ','イッタラ iittala','ウェッジウッド','サンリオ ハローキティ','ポケモンセンターオンライン ピカピカボックス','スヌーピー','ムーミン','Biople ビープル','マイケル・コース'];
const MEDIA = /gamepedia|macaro-ni|oricon|impress\.co|wwdjapan|rakuten|zozo|yahoo|amazon|google|bing|youtube|twitter|x\.com|instagram|note\.com|ameblo|livedoor|prtimes|trip\.com|travelbook|matsunosuke|iko-yo|tokubai|maquia/;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
for (const n of NAMES) {
  const p = await b.contexts()[0].newPage();
  console.log('\n## ' + n);
  try {
    await p.goto('https://www.bing.com/search?q=' + encodeURIComponent(n + ' 福袋 2027 公式'), { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(2500);
    const ls = await p.evaluate(() => [...document.querySelectorAll('li.b_algo h2 a')].map(a => a.innerText.trim().slice(0,50) + ' | ' + a.href));
    const keep = ls.filter(l => !MEDIA.test(l.split(' | ')[1] || ''));
    console.log('全 ' + ls.length + '・媒体を除く ' + keep.length);
    keep.slice(0, 5).forEach(l => console.log('- ' + l.slice(0, 200)));
  } catch (e) { console.log('失敗: ' + String(e).slice(0, 120)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
