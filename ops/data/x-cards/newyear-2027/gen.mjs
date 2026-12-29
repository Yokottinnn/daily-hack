// node ops/data/x-cards/newyear-2027/gen.mjs : card.html を 1080x1080 の jpeg にする
import { chromium } from 'playwright';
import path from 'node:path'; import { fileURLToPath } from 'node:url';
const d = path.dirname(fileURLToPath(import.meta.url));
const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--no-sandbox'] });
const p = await b.newPage({ viewport: { width: 1080, height: 1080 } });
await p.goto('file://' + path.join(d, 'card.html')); await p.waitForTimeout(1200);
await p.screenshot({ path: path.join(d, '../../../../public/images/x-social-newyear-2027/x/1-card.jpg'), type: 'jpeg', quality: 92 });
await b.close();
