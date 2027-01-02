import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || 18810}`);
const p = await b.contexts()[0].newPage();
try {
  await p.goto('https://x.com/i/status/2138835700766355578', { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForSelector('article', { timeout: 30000 }); await p.waitForTimeout(4000);
  const idx = await p.evaluate(() => [...document.querySelectorAll('article')].findIndex(a => /まめポン/.test(a.innerText)));
  if (idx < 0) console.log('like: 対象の記事が見つからない。押さない');
  else {
    const a = p.locator('article').nth(idx);
    if (await a.locator('[data-testid="unlike"]').count()) console.log('like: もう押してある');
    else { await a.locator('[data-testid="like"]').click(); await p.waitForTimeout(2000); console.log('like: 押した → ' + ((await a.locator('[data-testid="unlike"]').count()) ? '確認 OK' : '確認できず')); }
  }
} catch (e) { console.log('like: 失敗 ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
process.exit(0);
