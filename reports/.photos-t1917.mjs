import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const SITES = [
  ['toranomon', 'https://www.toranomonhills.com/ja/'],
  ['azabudai', 'https://www.azabudai-hills.com/'],
  ['yaesu', 'https://www.yaesu.tokyo-midtown.com/'],
];
const DIR = process.env.PHOTO_DIR;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const t0 = Date.now();
for (const [key, url] of SITES) {
  if (Date.now() - t0 > 200000) { console.log(`- ${key}: 時間切れで飛ばした`); continue; }
  const pg = await ctx.newPage();
  try {
    await pg.setViewportSize({ width: 1440, height: 900 }).catch(() => {});
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    console.log(`## ${key} — ${url}\n- HTTP ${r ? r.status() : '?'}`);
    await pg.waitForTimeout(3500);
    for (let i = 0; i < 6; i++) { await pg.mouse.wheel(0, 900).catch(() => {}); await pg.waitForTimeout(500); }
    const cands = await pg.evaluate(() => {
      const out = [];
      for (const im of document.images) {
        const u = im.currentSrc || im.src;
        if (u && im.naturalWidth >= 900 && im.naturalHeight >= 500) out.push([u, im.naturalWidth, im.naturalHeight]);
      }
      for (const el of document.querySelectorAll('*')) {
        const m = /url\("?([^")]+)"?\)/.exec(getComputedStyle(el).backgroundImage || '');
        if (m && /\.(jpe?g|png|webp)/i.test(m[1])) out.push([new URL(m[1], location.href).href, 0, 0]);
      }
      return out;
    });
    const seen = new Set(); let n = 0;
    for (const [u, w, h] of cands) {
      if (seen.has(u) || /logo|icon|sprite|favicon|sns/i.test(u)) continue;
      seen.add(u);
      try {
        const resp = await ctx.request.get(u, { timeout: 20000, headers: { Referer: url } });
        const buf = await resp.body();
        if (!resp.ok() || buf.length < 60000) continue;
        const ext = (u.split('?')[0].split('.').pop() || 'jpg').toLowerCase().slice(0, 4);
        n++; if (n > 4) break;
        fs.writeFileSync(path.join(DIR, `${key}-${n}.${ext}`), buf);
        console.log(`- ${key}-${n}.${ext}: ${w}x${h}・${buf.length} bytes・元: ${u}`);
      } catch (e) { /* 次へ */ }
    }
    if (n === 0) console.log(`- 条件に合う画像は 0 枚（候補 ${cands.length} 件）`);
  } catch (e) { console.log(`- ${key}: 失敗 ${String(e).slice(0, 160)}`); }
  await pg.close().catch(() => {});
}
await b.close().catch(() => {});
