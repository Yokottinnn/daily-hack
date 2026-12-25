#!/bin/bash
# x769（2026-12-25・読むだけ・$0）: 福袋まとめの「公式で確かめる」と写真づくり。macaroni のまとめが指していた各社の公式の福袋ページ（12 社ぶん）を開き、ページの題名・福袋/円/予約/販売/中身の行・代表画像（og:image）のアドレスを出す。代表画像は 600KB 以下なら $OPS_REPORT_DIR/fukubukuro-img/ に保存する。何も押さない・買わない。ログインが要るページは読まない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x769-read-fukubukuro-fashion-official.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR/fukubukuro-img"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋の公式ページ（ファッション・雑貨・コスメ・$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x769.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
import fs from 'node:fs';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const NAMES = ["ジェラートピケ","3COINS","salut!","貝印","ハリオ","ブルーノ","Zoff","Cosme Kitchen","よーじや","Afternoon Tea"];
const b0 = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const lp = await b0.contexts()[0].newPage();
await lp.goto('https://macaro-ni.jp/178912?page=4', { waitUntil: 'domcontentloaded', timeout: 30000 }); await lp.waitForTimeout(5000);
const LIST = await lp.evaluate((NAMES) => { const out = []; let cur = ''; for (const el of document.querySelectorAll('h2,h3,h4,a')) { if (/^H[234]$/.test(el.tagName)) { cur = el.innerText.trim(); continue; } const t = (el.innerText || '').trim(); if (/公式サイト|予約・購入|購入サイト|USAGI/.test(t) && el.href) { const n = NAMES.find(x => cur === x || cur.startsWith(x)); if (n && !out.find(o => o[0] === n)) out.push([n, el.href]); } } return out; }, NAMES);
await lp.close().catch(() => {}); await b0.close().catch(() => {});
LIST.push(["高島屋", "https://www.takashimaya.co.jp/shopping/special/fukubukuro/"]);
console.log('対象 ' + LIST.length + ' 件');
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
