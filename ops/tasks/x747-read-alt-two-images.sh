#!/bin/bash
# x747（2026-12-20・投稿しない）: 画像を 2 枚添付した直後の ALT の入口の数と、最初の入口を押した編集画面の作りを読む。保存もポストもせず、ページを閉じる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x747-read-alt-two-images.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
IMGS="$(ls "$W"/data/x-xc-news-artists-2027/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# ALT・画像 2 枚（$(date '+%F %T') JST・投稿しない）" > "$OUT"
[ -z "$PWDIR" ] || [ -z "$IMGS" ] && { echo "playwright-core か画像が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x747.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const p = await b.contexts()[0].newPage();
const dump = (label) => p.evaluate((label) => {
  const out = [label];
  for (const el of document.querySelectorAll('button,[role=button],a,[data-testid],textarea,[role=tab],[role=dialog]')) {
    const a = { tag: el.tagName.toLowerCase(), testid: el.getAttribute('data-testid'), aria: el.getAttribute('aria-label'), text: (el.innerText || '').trim().slice(0, 24) };
    if (/ALT|説明|代替|alt|編集|Edit|保存|Save|次|前|トリミング|dialog|tab|endEditing|attach|media/i.test(JSON.stringify(a)) || el.tagName === 'TEXTAREA') out.push(JSON.stringify(a));
  }
  return [...new Set(out)].slice(0, 45).join('\n');
}, label);
try {
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForSelector('[data-testid="tweetTextarea_0"]', { timeout: 30000 });
  await p.setInputFiles('input[type="file"][data-testid="fileInput"]', process.env.IMGS.split(','));
  await p.waitForTimeout(6000);
  console.log('altTextWrapper の数:', await p.locator('[data-testid="altTextWrapper"]').count());
  console.log(await dump('## 添付直後'));
  await p.locator('[data-testid="altTextWrapper"]').first().click();
  await p.waitForTimeout(3000);
  console.log('\n' + await dump('## 最初の入口を押した直後（保存しない）'));
} catch (e) { console.log('失敗', String(e).slice(0, 160)); } finally { await p.close().catch(() => {}); await b.close().catch(() => {}); }
JS
{ echo '```'; PW_DIR="$PWDIR" CDP_PORT="$PORT" IMGS="$IMGS" node "$S" 2>&1 | cut -c1-200 | head -110; echo '```'; } >> "$OUT"
rm -f "$S"; head -c 200 "$OUT"; exit 0
