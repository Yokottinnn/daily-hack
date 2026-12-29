import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
const t0 = Date.now();
const KEY = /休開市|年末年始|初市|初競り|カレンダー|休市/;
const LINE = /2027|令和9|1月[0-9０-９]+日|休市|開市|初市|初競り|セリ|見学/;
async function readPage(url) {
  const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
  await pg.waitForTimeout(2500);
  const title = await pg.title();
  const lines = await pg.evaluate((src) => { const re = new RegExp(src); return document.body.innerText.split('\n').map((x) => x.trim()).filter((x) => x && re.test(x)).slice(0, 18); }, LINE.source);
  console.log(`## ${url}\n- HTTP ${r ? r.status() : '?'}・題名: ${title}`);
  for (const l of lines) console.log(`  - ${l.slice(0, 170)}`);
}
try {
  await readPage('https://www.toyosu-market.or.jp/');
  const links = await pg.evaluate((src) => { const re = new RegExp(src); const seen = new Set(); const out = []; for (const a of document.querySelectorAll('a[href]')) { const t = (a.innerText || '').trim(); if (t && re.test(t) && !seen.has(a.href)) { seen.add(a.href); out.push([t.slice(0, 60), a.href]); } } return out.slice(0, 5); }, KEY.source);
  console.log(`- たどるリンク ${links.length} 本`);
  for (const [t, u] of links) {
    if (Date.now() - t0 > 200000) { console.log('- 時間切れ'); break; }
    console.log(`### ${t}`);
    try { await readPage(u); } catch (e) { console.log(`- 失敗 ${String(e).slice(0, 120)}`); }
  }
} catch (e) { console.log(`- 失敗 ${String(e).slice(0, 160)}`); }
await pg.close().catch(() => {});
await b.close().catch(() => {});
