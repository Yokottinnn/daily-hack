#!/bin/bash
# x652（2026-12-11・読むだけ・$0・**投稿しない**）: 新しい投稿画面（textarea 型）の ① 文字入力後の「ポスト」ボタンの状態 ② 画像を付けたときの DOM（プレビュー・削除ボタン・ALT の入口）③ ALT の入口を押したときの画面。最後に必ずページを閉じる（ポストは押さない。下書きの保存も押さない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x652-read-new-composer-attach.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
IMGS="$(ls "$D"/x-subway-station-ranking-2026/*.jpg 2>/dev/null | head -2 | paste -sd, -)"; IMG="$IMGS"
{ echo "# 新しい投稿画面で画像を付ける（$(date '+%F %T') JST・読むだけ・\$0・ポストは押さない）"; echo; echo "- 使う画像: ${IMG:-なし}"; echo; } > "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -z "$PWDIR" ] || [ -z "$IMG" ] && { echo "playwright-core か画像が無い" >> "$OUT"; head -c 200 "$OUT"; exit 0; }
S="$RDIR/.x652.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const p = await ctx.newPage();
const dump = async (label) => {
  const r = await p.evaluate(() => { const d = document.querySelector('[role=dialog]') || document;
    const sh = e => ({ tag: e.tagName, role: e.getAttribute('role'), aria: (e.getAttribute('aria-label') || '').slice(0, 30), t: (e.innerText || '').trim().slice(0, 14), dis: e.disabled || e.getAttribute('aria-disabled'), tid: e.getAttribute('data-testid'), slot: e.getAttribute('data-slot') });
    return { btns: Array.from(d.querySelectorAll('button,[role=button]')).map(sh).filter(x => x.aria || x.t).slice(0, 45),
      imgs: Array.from(d.querySelectorAll('img')).map(i => ({ w: i.naturalWidth, alt: (i.alt || '').slice(0, 20), src: (i.src || '').slice(0, 30) })).slice(0, 12),
      slots: Array.from(d.querySelectorAll('[data-slot]')).map(e => e.getAttribute('data-slot')).filter((v, i, a) => a.indexOf(v) === i).slice(0, 40),
      textareas: Array.from(d.querySelectorAll('textarea')).map(e => ({ aria: e.getAttribute('aria-label'), ph: e.placeholder, len: e.value.length })) }; });
  console.log('### ' + label + '\n```\n' + JSON.stringify(r).slice(0, 4500) + '\n```');
};
try {
  const dumpAll = async (label) => {
    const r = await p.evaluate(() => { const ds = Array.from(document.querySelectorAll('[role=dialog]')); return { dialogs: ds.length, last: (() => { const d = ds[ds.length - 1] || document; return {
      textareas: Array.from(d.querySelectorAll('textarea,[contenteditable=true],[role=textbox]')).map(e => ({ tag: e.tagName, aria: (e.getAttribute('aria-label')||'').slice(0,30), ph: e.placeholder || e.getAttribute('data-placeholder') || '', len: (e.value||e.innerText||'').length })),
      btns: Array.from(d.querySelectorAll('button,[role=button]')).map(e => ({ aria: (e.getAttribute('aria-label')||'').slice(0,40), t: (e.innerText||'').trim().slice(0,16), dis: e.disabled || e.getAttribute('aria-disabled') })).filter(x => (x.aria||x.t) && x.aria !== 'もっと見る').slice(0, 40) }; })() }; });
    console.log('### ' + label + '\n```\n' + JSON.stringify(r).slice(0, 3500) + '\n```');
  };
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 25000 });
  const ta = p.locator('[role=dialog] textarea').first();
  await ta.waitFor({ state: 'visible', timeout: 20000 });
  await ta.click(); await p.keyboard.insertText('x652 test');
  const imgs = process.env.IMGS.split(',');
  await p.locator('[role=dialog] input[type=file]').first().setInputFiles(imgs);
  await p.waitForTimeout(9000);
  await dumpAll('画像 ' + imgs.length + ' 枚を dialog 内の input に直接入れて 9 秒後');
  const alt = p.locator('[role=dialog] button[aria-label="説明を追加"]');
  console.log('説明を追加 ボタン数: ' + await alt.count());
  if (await alt.count()) { await alt.first().click({ timeout: 5000 }).catch(e => console.log('クリック失敗 ' + String(e).slice(0, 100))); await p.waitForTimeout(2500); await dumpAll('説明を追加を押したあと（最後のダイアログ）'); }
  await p.close({ runBeforeUnload: false }).catch(() => {});
  // 返信欄: 自分の投稿のページを開く（返信は押さない）
  const q = await ctx.newPage();
  await q.goto('https://x.com/heng_ji31590/status/' + process.env.STATUS, { waitUntil: 'domcontentloaded', timeout: 25000 });
  await q.waitForTimeout(6000);
  const rr = await q.evaluate(() => ({ ta: Array.from(document.querySelectorAll('textarea,[contenteditable=true],[role=textbox]')).map(e => ({ tag: e.tagName, aria: (e.getAttribute('aria-label')||'').slice(0,30), tid: e.getAttribute('data-testid'), ph: e.placeholder || '' })).slice(0, 6),
    btns: Array.from(document.querySelectorAll('main button,main [role=button]')).map(e => ({ aria: (e.getAttribute('aria-label')||'').slice(0,24), t: (e.innerText||'').trim().slice(0,10), tid: e.getAttribute('data-testid') })).filter(x => /返信|ポスト|reply|Reply/.test(x.aria + x.t + x.tid)).slice(0, 15) }));
  console.log('### 返信欄（投稿ページ）\n```\n' + JSON.stringify(rr).slice(0, 1800) + '\n```');
  await q.close().catch(() => {});
} catch (e) { console.log('エラー ' + String(e).slice(0, 300)); } finally { }
await b.close().catch(() => {});
JS
RES="$RDIR/.x652-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMGS="$IMGS" STATUS=2130645642733351261 "$NODE_BIN" "$S" > "$RES" 2>&1 &
PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 150 ] && { kill "$PID" 2>/dev/null; echo "150 秒で打ち切り" >> "$RES"; break; }; sleep 2; done
cat "$RES" >> "$OUT"; rm -f "$S" "$RES"; echo "ポストは押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
