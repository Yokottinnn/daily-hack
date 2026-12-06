#!/bin/bash
# **有明ガーデンの記事を実際に開き、「手帳を選ぶ」の青いボタンの正体（要素・クラス・親）を読む（t1740・読むだけ）。** 2026-12-07 blog3: AdSense の広告インテントのチップかを確かめる。
# ログインが要るページの本文は保存しない（要素の名前・クラスだけ）。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1740"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-ad-chip-1207.md"
mkdir -p "$RDIR"
{ echo "# 「手帳を選ぶ」の青いボタンの正体（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-amz-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
// [id, 店, 検索語, 既存の ASIN]
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
for (const url of ['https://daily-hack.fieldbeside.com/posts/ariake-garden-mochitsuki-2027/']) {
  console.log(`\n## ${url}`);
  try {
    await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(4000);
    for (let y = 0; y < 8; y++) { await pg.mouse.wheel(0, 700); await pg.waitForTimeout(1200); }
    const r = await pg.evaluate(() => {
      const out = [];
      const all = [...document.querySelectorAll('body *')];
      const hits = all.filter((e) => e.children.length === 0 && /手帳を選/.test(e.textContent || ''));
      for (const e of hits.slice(0, 3)) {
        const chain = []; let p = e;
        for (let i = 0; i < 7 && p && p !== document.body; i++) { chain.push(`${p.tagName.toLowerCase()}${p.id ? '#' + p.id : ''}${p.className && typeof p.className === 'string' ? '.' + p.className.trim().split(/\s+/).join('.') : ''}${[...p.attributes].filter((a) => /^(data-|aria-|role|style)/.test(a.name)).slice(0, 6).map((a) => `[${a.name}=${a.value.slice(0, 60)}]`).join('')}`); p = p.parentElement; }
        out.push({ text: e.textContent.trim().slice(0, 40), chain, html: (e.closest('a, button, [role=button]') || e).outerHTML.slice(0, 600) });
      }
      const gp = [...document.querySelectorAll('.google-auto-placed, ins.adsbygoogle, [id^=google_ads], iframe[src*="googleads"], iframe[src*="doubleclick"], iframe[id^=aswift]')].slice(0, 12).map((e) => `${e.tagName.toLowerCase()}#${e.id || ''}.${(e.className || '').toString().slice(0, 60)}${e.getAttribute('data-ad-hide') != null ? ' [data-ad-hide]' : ''}`);
      return { hits: out, gp, totalHits: hits.length };
    });
    console.log(JSON.stringify(r, null, 1).slice(0, 6000));
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
await pg.close().catch(() => {});
process.exit(0);
JSEOF
run_limited() {
  local lim="$1"; shift
  "$@" &
  local pid=$! t0; t0=$(date +%s)
  while kill -0 "$pid" 2>/dev/null; do
    [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }
    sleep 2
  done
  wait "$pid" 2>/dev/null
}
run_limited 150 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
