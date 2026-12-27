#!/bin/bash
# x776（2026-12-27・読むだけ・$0）: 福袋まとめの写真が無い社の画像を、画像検索の上位から取る（利用者「ロゴでも検索で取れる画像でもいい、必ず全部」）。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x776-read-fukubukuro-photos-b.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR/fukubukuro-img"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋の写真（b・$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x776.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
import fs from 'node:fs';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const LIST = [["pokemon","ポケモンセンター ピカピカボックス 2027"],["snoopy","スヌーピー 福袋 2027"],["moomin","ムーミン アラビア 福袋 2027"],["iittala","イッタラ 福袋 2027"],["wedgwood","ウェッジウッド 福袋 2027"],["kai","貝印 関孫六 福袋 2027"],["muji","無印良品 福缶 2027"],["cosmekitchen","コスメキッチン 福袋 2027"],["biople","Biople 福袋 2027"],["takashimaya","高島屋 福袋 2027"]];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
for (const [key, q] of LIST) {
  const p = await b.contexts()[0].newPage();
  console.log('\n## ' + key + '（' + q + '）');
  try {
    await p.goto('https://www.bing.com/images/search?q=' + encodeURIComponent(q) + '&form=HDRSC2', { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(3000);
    const cands = await p.evaluate(() => [...document.querySelectorAll('a.iusc')].slice(0, 8).map(a => { try { const m = JSON.parse(a.getAttribute('m')); return [m.murl, m.purl, m.t]; } catch (e) { return null; } }).filter(Boolean));
    console.log('候補 ' + cands.length);
    let saved = 0;
    for (const [murl, purl, t] of cands) {
      if (saved >= 2) break;
      try {
        const r = await p.request.get(murl, { timeout: 15000 });
        const buf = await r.body();
        if (!r.ok() || buf.length < 8000 || buf.length > 900000) continue;
        const ext = /png/i.test(r.headers()['content-type'] || '') ? 'png' : /webp/i.test(r.headers()['content-type'] || '') ? 'webp' : 'jpg';
        const f = `${process.env.IMG_DIR}/${key}-${saved + 1}.${ext}`; fs.writeFileSync(f, buf); saved++;
        console.log(`- 保存: ${key}-${saved}.${ext} (${buf.length} bytes) ／ 元ページ ${String(purl).slice(0, 90)} ／ ${String(t).slice(0, 40)}`);
      } catch (e) { /* 次の候補へ */ }
    }
    if (!saved) console.log('- 取れなかった');
  } catch (e) { console.log('失敗: ' + String(e).slice(0, 120)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG_DIR="$RDIR/fukubukuro-img" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
