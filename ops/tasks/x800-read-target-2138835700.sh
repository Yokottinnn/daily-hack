#!/bin/bash
# x800（2026-12-28・読むだけ・$0）: x780 で拾った伸びている投稿 14 本を、投稿のページを開いて本文・日付・いいね数・画像を読む（syndication が空だったため）。何も押さない。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x800-read-target-2138835700c.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 指された投稿の本文（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x800.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const IDS = ['2138835700766355578'];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const mask = s => String(s || '').replace(/@[A-Za-z0-9_]{2,15}/g, '@<伏せ>');
for (const id of IDS) {
  const p = await b.contexts()[0].newPage();
  console.log('\n### ' + id);
  try {
    await p.goto('https://x.com/i/status/' + id, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForSelector('article', { timeout: 30000 });
    await p.waitForTimeout(4000);
    const arts = await p.evaluate(() => [...document.querySelectorAll('article')].map(a => ({
      t: (a.querySelector('[data-testid="tweetText"]') || {}).innerText || '',
      time: (a.querySelector('time') || {}).dateTime || '',
      u: ((a.querySelector('[data-testid="User-Name"]') || {}).innerText || '').replace(/\s+/g, ' ').slice(0, 40)
    })));
    arts.forEach((r, i) => console.log(`- [${i}] ${r.time} ／ ${mask(r.u)}\n` + mask(r.t).slice(0, 500)));
  } catch (e) { console.log('- 失敗: ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
