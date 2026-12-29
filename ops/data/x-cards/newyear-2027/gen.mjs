// node ops/data/x-cards/newyear-2027/gen.mjs : card.html（B案）と card-a.html（A案）を 1080x1080 の jpeg にする
import { chromium } from 'playwright';
import path from 'node:path'; import { fileURLToPath } from 'node:url';
const d = path.dirname(fileURLToPath(import.meta.url));
const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--no-sandbox'] });
const p = await b.newPage({ viewport: { width: 1080, height: 1080 } });
for (const [src, out] of [['card-a.html', '1-card-a.jpg'], ['card.html', '2-card-b.jpg']]) {
  await p.goto('file://' + path.join(d, src)); await p.waitForTimeout(1200);
  await p.screenshot({ path: path.join(d, '../../../../public/images/x-social-newyear-2027/x', out), type: 'jpeg', quality: 92 });
}
await b.close();
