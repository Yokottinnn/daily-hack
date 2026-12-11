#!/bin/bash
# x647（2026-12-11・読むだけ・$0）: x644 の続き。入力欄が出ない原因のダイアログの中身を読む。予約 2 本が「wait-textarea 30 秒タイムアウト」で出なかった原因を読む。① post-via-playwright.js の画面を開く部分（先頭 80 行）② いま自動化 Chrome で x.com/compose/post を開き、入力欄が出るかを 20 秒測る（何も入力・押さない）③ 開いているタブの数と URL（ホストだけ）。他人のハンドルは出さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x647-diagnose-compose.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{ echo "# 投稿画面が開かない原因（$(date '+%F %T') JST・読むだけ・\$0）"; echo; echo "## 1. post-via-playwright.js の先頭"; echo '```js'; grep -n -E 'navigate-compose|wait-textarea|goto|dialog|Escape|mask|sheet' "$W/scripts/post-via-playwright.js" 2>&1 | cut -c1-220 | head -40; echo '```'; echo; } > "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -z "$PWDIR" ] && { echo "playwright-core なし" >> "$OUT"; head -c 200 "$OUT"; exit 0; }
S="$RDIR/.x647.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
console.log('## 2. 開いているタブ（ホストと path の頭だけ）\n```');
const pages = ctx.pages(); console.log('タブ数 ' + pages.length);
for (const p of pages.slice(0, 20)) { try { const u = new URL(p.url()); console.log(u.host + u.pathname.slice(0, 30)); } catch { console.log(p.url().slice(0, 40)); } }
console.log('```\n\n## 3. compose を開いて入力欄を 20 秒測る\n```');
const p = await ctx.newPage();
try {
  const t0 = Date.now();
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 25000 });
  console.log('goto 完了 ' + (Date.now() - t0) + 'ms ／ url=' + new URL(p.url()).pathname);
  const sel = 'div[data-testid^="tweetTextarea_"][contenteditable="true"]';
  try { await p.waitForSelector(sel, { state: 'visible', timeout: 20000 }); console.log('入力欄 出た ' + (Date.now() - t0) + 'ms'); }
  catch { console.log('入力欄 20 秒で出ない');
    const body = await p.evaluate(() => (document.body.innerText || '').replace(/@\w+/g, '@<伏せ>').slice(0, 300).replace(/\n/g, ' / '));
    console.log('本文の頭: ' + body);
    const dl = await p.evaluate(() => ({
      ce: Array.from(document.querySelectorAll('[contenteditable],[role=textbox],textarea,input[type=text],[data-testid*=extarea],[data-testid*=Editor],[data-testid*=editor],.public-DraftEditor-content')).map(e => ({tag: e.tagName, ce: e.getAttribute('contenteditable'), role: e.getAttribute('role'), tid: e.getAttribute('data-testid'), aria: (e.getAttribute('aria-label')||'').slice(0,40), vis: !!(e.offsetWidth||e.offsetHeight), cls: (e.className||'').toString().slice(0,60)})),
      dlgTids: Array.from(document.querySelectorAll('[role=dialog] [data-testid]')).map(e => e.getAttribute('data-testid')).slice(0, 25),
      dlgHtml: (document.querySelector('[role=dialog]')||{outerHTML:''}).outerHTML.replace(/>\\s+</g,'><').slice(0, 1800)
    }));
    console.log('編集欄候補: ' + JSON.stringify(dl.ce)); console.log('ダイアログ内 testid: ' + dl.dlgTids.join(',')); console.log('ダイアログ HTML 頭: ' + dl.dlgHtml);
    await p.waitForTimeout(8000);
    console.log('8 秒後 tweetTextarea の数: ' + await p.evaluate(() => document.querySelectorAll('[data-testid^=tweetTextarea]').length));
    console.log('dialogs=' + await p.evaluate(() => document.querySelectorAll('[role=dialog]').length) + ' textareas=' + await p.evaluate(() => document.querySelectorAll('[data-testid^=tweetTextarea]').length)); }
} catch (e) { console.log('エラー ' + String(e).slice(0, 200)); } finally { await p.close().catch(() => {}); }
console.log('```');
await b.close().catch(() => {});
JS
RES="$RDIR/.x647-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" "$NODE_BIN" "$S" > "$RES" 2>&1 &
PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 120 ] && { kill "$PID" 2>/dev/null; echo "120 秒で打ち切り" >> "$RES"; break; }; sleep 2; done
cat "$RES" >> "$OUT"; rm -f "$S" "$RES"; echo "何も入力していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
