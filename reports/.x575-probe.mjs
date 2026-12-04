import { createRequire } from 'node:module';
const req = createRequire(process.env.W + '/node_modules/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP('http://127.0.0.1:18810');
const ctx = b.contexts()[0]; const p = await ctx.newPage();
try {
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 30000 });
  let ok = false; try { await p.waitForSelector('div[data-testid^="tweetTextarea_"][contenteditable="true"]', { timeout: 20000 }); ok = true; } catch (_) {}
  console.log('url=' + p.url()); console.log('textarea=' + ok);
  const t = await p.evaluate(() => (document.body.innerText || '').slice(0, 300).replace(/\s+/g, ' ')); console.log('見えている文字（先頭）: ' + t);
  await p.screenshot({ path: process.env.SHOT });
} catch (e) { console.log('ERR ' + String(e.message).slice(0, 200)); }
await p.close(); process.exit(0);
