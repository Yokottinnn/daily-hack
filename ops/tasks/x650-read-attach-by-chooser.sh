#!/bin/bash
# x650（2026-12-11・読むだけ・$0・**投稿しない**）: 新しい投稿画面（textarea 型）の ① 文字入力後の「ポスト」ボタンの状態 ② 画像を付けたときの DOM（プレビュー・削除ボタン・ALT の入口）③ ALT の入口を押したときの画面。最後に必ずページを閉じる（ポストは押さない。下書きの保存も押さない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x650-read-new-composer-attach.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
IMG="$(ls "$D"/x-*/*.jpg 2>/dev/null | head -1)"
{ echo "# 新しい投稿画面で画像を付ける（$(date '+%F %T') JST・読むだけ・\$0・ポストは押さない）"; echo; echo "- 使う画像: ${IMG:-なし}"; echo; } > "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -z "$PWDIR" ] || [ -z "$IMG" ] && { echo "playwright-core か画像が無い" >> "$OUT"; head -c 200 "$OUT"; exit 0; }
S="$RDIR/.x650.mjs"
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
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 25000 });
  const ta = p.locator('[role=dialog] textarea').first();
  await ta.waitFor({ state: 'visible', timeout: 20000 });
  await ta.click(); await p.keyboard.insertText('x650 test');
  await p.waitForTimeout(1200);
  console.log('textarea の値の長さ: ' + await ta.evaluate(e => e.value.length));
  await dump('文字を入れたあと');
  const fiInfo = await p.evaluate(() => Array.from(document.querySelectorAll('input[type=file]')).map(e => ({inDialog: !!e.closest('[role=dialog]'), vis: !!(e.offsetWidth||e.offsetHeight), accept: (e.accept||'').slice(0,20)})));
  console.log('file input: ' + JSON.stringify(fiInfo));
  const [fc] = await Promise.all([p.waitForEvent('filechooser', { timeout: 8000 }).catch(() => null), p.locator('[role=dialog] button[aria-label="メディアを追加"]').first().click({ timeout: 5000 }).catch(e => console.log('メディアを追加 クリック失敗 ' + String(e).slice(0,100)))]);
  if (fc) { await fc.setFiles(process.env.IMG); console.log('filechooser で添付した'); } else { console.log('filechooser が出ない。dialog 内の input に直接入れる');
    const di = p.locator('[role=dialog] input[type=file]').first(); if (await di.count()) await di.setInputFiles(process.env.IMG); else console.log('dialog 内に input なし'); }
  await p.waitForTimeout(9000);
  await dump('画像を付けて 9 秒後');
  const altBtn = p.locator('[role=dialog] button[aria-label*="説明"], [role=dialog] [role=button][aria-label*="説明"], [role=dialog] button:has-text("説明を追加"), [role=dialog] [role=button]:has-text("説明を追加"), [role=dialog] button:has-text("ALT"), [role=dialog] button:has-text("編集")').first();
  console.log('ALT の入口 候補数: ' + await p.locator('[role=dialog] [aria-label*="説明"], [role=dialog] [aria-label*="ALT"], [role=dialog] :text("説明を追加"), [role=dialog] :text("ALT"), [role=dialog] :text("編集")').count());
  if (await altBtn.count()) { await altBtn.click({ timeout: 5000 }).catch(e => console.log('ALT クリック失敗 ' + String(e).slice(0, 100))); await p.waitForTimeout(2500); await dump('ALT の入口を押したあと'); }
} catch (e) { console.log('エラー ' + String(e).slice(0, 300)); } finally { await p.close({ runBeforeUnload: false }).catch(() => {}); }
await b.close().catch(() => {});
JS
RES="$RDIR/.x650-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG="$IMG" "$NODE_BIN" "$S" > "$RES" 2>&1 &
PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 150 ] && { kill "$PID" 2>/dev/null; echo "150 秒で打ち切り" >> "$RES"; break; }; sleep 2; done
cat "$RES" >> "$OUT"; rm -f "$S" "$RES"; echo "ポストは押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
