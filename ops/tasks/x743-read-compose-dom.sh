#!/bin/bash
# x743（2026-12-20・読むだけ・$0）: 投稿画面（x.com/compose/post）の入力欄が今どんな作りか読む。何も入力せず何も押さない。post-via-playwright.js の目印付け（x654）の中身も読む。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x743-read-compose-dom.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
{ echo "# 投稿画面の作り（$(date '+%F %T') JST・読むだけ）"; echo; echo "## post-via-playwright.js の目印付け（47〜66 行）"; echo '```'; sed -n 44,68p "$W/scripts/post-via-playwright.js" | cut -c1-220; echo '```'; } > "$OUT" 2>&1
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x743.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0]; const p = await ctx.newPage();
try {
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForTimeout(6000);
  console.log('url', p.url());
  const info = await p.evaluate(() => {
    const out = [];
    for (const el of document.querySelectorAll('textarea,[contenteditable],[role="textbox"],input[type=file],[data-testid*="weet"],[data-testid*="ost"],button[aria-label],[role=button][aria-label]')) {
      const a = {}; for (const n of ['tag','role','contenteditable','data-testid','aria-label','placeholder','type','name']) { const v = n === 'tag' ? el.tagName.toLowerCase() : el.getAttribute(n); if (v) a[n] = String(v).slice(0, 60); }
      out.push(JSON.stringify(a));
    }
    return [...new Set(out)].slice(0, 60);
  });
  console.log(info.join('\n'));
} catch (e) { console.log('開けない', String(e).slice(0, 150)); } finally { await p.close(); await b.close().catch(() => {}); }
JS
{ echo; echo "## 投稿画面の要素（入力欄・ボタンの属性だけ。本文なし）"; echo '```'; PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" 2>&1 | cut -c1-220 | head -80; echo '```'; } >> "$OUT"
rm -f "$S"; head -c 200 "$OUT"; exit 0
