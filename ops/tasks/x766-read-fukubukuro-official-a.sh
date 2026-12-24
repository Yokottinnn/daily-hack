#!/bin/bash
# x766（2026-12-25・読むだけ・$0）: 福袋まとめの「公式で確かめる」と写真づくり。macaroni のまとめが指していた各社の公式の福袋ページ（12 社ぶん）を開き、ページの題名・福袋/円/予約/販売/中身の行・代表画像（og:image）のアドレスを出す。代表画像は 600KB 以下なら $OPS_REPORT_DIR/fukubukuro-img/ に保存する。何も押さない・買わない。ログインが要るページは読まない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x766-read-fukubukuro-official-a.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR/fukubukuro-img"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋の公式ページ（a・$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x766.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
import fs from 'node:fs';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const LIST = [["スターバックス", "https://www.starbucks.co.jp/youkou/luckybag/"], ["ミスタードーナツ", "https://www.misterdonut.jp/m_menu/goods/fukubukuro2027_lp/"], ["タリーズ", "https://www.tullys.co.jp/cpn/happybag2027/"], ["コメダ珈琲店", "https://www.komeda.co.jp/news/detail.html?cat=2&article=20251391"], ["ドトール", "https://www.doutor.co.jp/dcs/campaign/2027_fukubukuro/index.html"], ["サンマルクカフェ", "https://saintmarc-cafe-happybag.com/"], ["ゴディバ", "https://www.godiva.co.jp/items/happy_bag_newyear.html"], ["クリスピー・クリーム・ドーナツ", "https://krispykreme.jp/news/16718/"], ["ベイク チーズタルト", "https://bake-the-online.com/products/bake-cheese-tart-happy-box2027"], ["祇園辻利", "https://shop.giontsujiri.co.jp/collections/happybag2027"], ["カルディ", "https://www.kaldi.co.jp/news/pickup/fukubukuro.html"], ["モスバーガー", "https://www.mos.jp/oc/haikyu2611/"]];
const KEY = /福袋|ハッピーバッグ|HAPPY ?BAG|[0-9,]+円|予約|販売|受付|抽選|中身|内容|入り/;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
for (const [name, url] of LIST) {
  const p = await ctx.newPage();
  console.log(`\n## ${name}\n- ${url}`);
  try {
    await p.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(3500);
    const info = await p.evaluate(() => ({ t: document.title, og: (document.querySelector('meta[property="og:image"]') || {}).content || '', lines: (document.querySelector('main') || document.body).innerText.split('\n').map(s => s.trim()).filter(Boolean) }));
    const hit = [...new Set(info.lines.filter(l => KEY.test(l) && l.length >= 5 && l.length < 130))].slice(0, 14);
    console.log(`- 題名: ${info.t.slice(0, 70)}／行 ${info.lines.length}・該当 ${hit.length}`);
    hit.forEach(l => console.log('  - ' + l));
    if (info.og) {
      const og = new URL(info.og, url).href;
      console.log('- 代表画像: ' + og);
      try {
        const r = await p.request.get(og, { timeout: 15000 });
        const buf = await r.body();
        const ext = /png/i.test(r.headers()['content-type'] || '') ? 'png' : 'jpg';
        if (buf.length > 3000 && buf.length <= 600000) { const f = `${process.env.IMG_DIR}/${name.replace(/[^A-Za-z0-9ぁ-んァ-ン一-龥]/g, '_')}.${ext}`; fs.writeFileSync(f, buf); console.log(`- 保存: ${f.split('/').pop()} (${buf.length} bytes)`); }
        else console.log(`- 保存しない（${buf.length} bytes）`);
      } catch (e) { console.log('- 画像の取得に失敗: ' + String(e).slice(0, 80)); }
    } else console.log('- 代表画像なし');
  } catch (e) { console.log('- 失敗: ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG_DIR="$RDIR/fukubukuro-img" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
