// node ops/data/x-cards/newyear-2027/gen-gif.mjs : card-a.html / card.html の setT(t) を 20 コマ撮って ffmpeg で GIF（ループ）にする
import { chromium } from 'playwright'; import path from 'node:path'; import fs from 'node:fs'; import { execFileSync } from 'node:child_process'; import { fileURLToPath } from 'node:url';
const d = path.dirname(fileURLToPath(import.meta.url)); const out = path.join(d, '../../../../public/images/x-social-newyear-2027/x');
const N = 20, FPS = 10, tmp = fs.mkdtempSync('/tmp/nygif-');
const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--no-sandbox'] });
const p = await b.newPage({ viewport: { width: 1080, height: 1080 } });
for (const [src, name] of [['card-a.html', '1-card-a.gif'], ['card.html', '2-card-b.gif']]) {
  await p.goto('file://' + path.join(d, src)); await p.waitForTimeout(1200);
  for (let i = 0; i < N; i++) { await p.evaluate(t => window.setT(t), i / N); await p.screenshot({ path: path.join(tmp, `f${String(i).padStart(2, '0')}.png`) }); }
  execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-framerate', String(FPS), '-i', path.join(tmp, 'f%02d.png'), '-vf', 'scale=720:720:flags=lanczos,split[a][b];[a]palettegen=max_colors=160:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4', '-loop', '0', path.join(out, name)]);
  console.log(name, (fs.statSync(path.join(out, name)).size / 1048576).toFixed(2) + ' MB');
}
await b.close(); fs.rmSync(tmp, { recursive: true });
