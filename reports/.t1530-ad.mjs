import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const PAGES = [
  '/', '/category/wangan-life/', '/category/rankings/', '/category/campaigns/',
  '/posts/chuo-nenmatsu-gomi-tsukishima-2026/', '/posts/dream-tennis-ariake-2026/', '/posts/air-fryer-comparison-2026/',
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const t0 = Date.now();
for (const path of PAGES) {
  if (Date.now() - t0 > 175000) { console.log(`- ⏱ 時間切れ（${path} 以降は次の回）`); break; }
  const p = await ctx.newPage();
  await p.setViewportSize({ width: 1280, height: 900 });
  try {
    await p.goto('https://daily-hack.fieldbeside.com' + path, { waitUntil: 'load', timeout: 25000 });
    await p.waitForTimeout(6000);
    // 広告は遅れて入るので、ゆっくり下まで流して待つ（押さない・再読み込みしない）
    const h = await p.evaluate(() => document.documentElement.scrollHeight);
    for (let y = 0; y < Math.min(h, 9000); y += 700) { await p.evaluate((yy) => window.scrollTo(0, yy), y); await p.waitForTimeout(500); }
    await p.waitForTimeout(3000);
    const r = await p.evaluate(() => {
      const d = (e) => e ? e.tagName.toLowerCase() + (typeof e.className === 'string' && e.className.trim() ? '.' + e.className.trim().split(/\s+/).slice(0, 2).join('.') : '') : 'なし';
      const hasHideCss = [...document.styleSheets].some((s) => { try { return [...s.cssRules].some((r) => (r.cssText || '').includes('data-ad-hide')); } catch { return false; } });
      const ads = [...document.querySelectorAll('.google-auto-placed')].map((el) => {
        const par = el.parentElement; const cs = getComputedStyle(el); const rc = el.getBoundingClientRect();
        return { hide: el.hasAttribute('data-ad-hide'), disp: cs.display, h: Math.round(rc.height), prev: d(el.previousElementSibling), next: d(el.nextElementSibling), par: d(par) + '(' + getComputedStyle(par).display + ')' };
      });
      return { ads, hasHideCss, anchor: !!document.querySelector('ins.adsbygoogle[data-anchor-status], .google-anchor, [id^="aswift"]') };
    });
    console.log(`\n## ${path}\n- 隠す CSS が読み込まれている: ${r.hasHideCss ? 'はい' : '**いいえ**'}／自動広告の入れ物: **${r.ads.length}** 個`);
    for (const a of r.ads) console.log(`- ${a.hide ? '🙈隠した' : (a.disp === 'none' ? '🙈隠れた(CSS)' : '👁見える')} 高さ${a.h}px｜前=${a.prev}｜次=${a.next}｜親=${a.par}`);
  } catch (e) { console.log(`\n## ${path}\n- ⚠️ 失敗: ${String(e).slice(0, 120)}`); }
  await p.close().catch(() => {});
}
process.exit(0);
