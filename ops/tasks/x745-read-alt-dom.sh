#!/bin/bash
# x745（2026-12-20・投稿しない）: 投稿画面に画像を 1 枚だけ添付して、ALT（画像の説明）の入口の作りを読む。ポストは押さず、最後にページを閉じる。post-via-playwright.js の ALT の箇所も読む。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x745-read-alt-dom.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
IMG="$(ls "$W"/data/x-xc-news-artists-2027/*.jpg 2>/dev/null | head -1)"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
{ echo "# ALT の入口の作り（$(date '+%F %T') JST・投稿しない）"; echo; echo "## post-via-playwright.js の ALT の箇所（110〜165 行）"; echo '```'; sed -n 110,165p "$W/scripts/post-via-playwright.js" | cut -c1-230; echo '```'; } > "$OUT" 2>&1
[ -z "$PWDIR" ] || [ -z "$IMG" ] && { echo "playwright-core か画像が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x745.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const p = await b.contexts()[0].newPage();
try {
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForSelector('[data-testid="tweetTextarea_0"]', { timeout: 30000 });
  await p.setInputFiles('input[type="file"][data-testid="fileInput"]', process.env.IMG);
  await p.waitForTimeout(5000);
  const info = await p.evaluate(() => {
    const out = [];
    for (const el of document.querySelectorAll('button,[role=button],a,[data-testid],textarea,[contenteditable]')) {
      const t = (el.innerText || '').trim().slice(0, 30);
      const a = { tag: el.tagName.toLowerCase(), testid: el.getAttribute('data-testid'), aria: el.getAttribute('aria-label'), text: t };
      if (/ALT|説明|代替|alt|画像|編集|Edit|削除|remove|media|attach|ポスト本文/i.test(JSON.stringify(a))) out.push(JSON.stringify(a));
    }
    return [...new Set(out)].slice(0, 50);
  });
  console.log(info.join('\n'));
} catch (e) { console.log('失敗', String(e).slice(0, 160)); } finally { await p.close().catch(() => {}); await b.close().catch(() => {}); }
JS
{ echo; echo "## 画像を 1 枚添付した直後の要素（ポストは押さない）"; echo '```'; PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG="$IMG" node "$S" 2>&1 | cut -c1-220 | head -70; echo '```'; } >> "$OUT"
rm -f "$S"; head -c 200 "$OUT"; exit 0
