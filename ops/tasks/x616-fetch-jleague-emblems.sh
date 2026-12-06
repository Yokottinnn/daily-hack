#!/bin/bash
# x616（2026-12-06・取得のみ・$0）: Jリーグ公式のエンブレム（https://www.jleague.jp/image/clubs/<クラブ>.svg）を J1 全クラブぶん取る。x615 で浦和の場所を確かめた。
# 商標・識別目的で使う（最上位ルール 17）。改変しない。画像は $OPS_REPORT_DIR/x616/ に置く。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x616-fetch-jleague-emblems.md"; IMG="$RDIR/x616"; mkdir -p "$IMG"
PWDIR=""; for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
PORT="${CDP_PORT:-18810}"
{ echo "# Jリーグ公式のエンブレムを取る（$(date '+%Y-%m-%d %H:%M') JST・\$0）"; echo; } > "$OUT"
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
SCRIPT="$RDIR/.x616.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
import fs from 'node:fs';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const IMG = process.env.IMG;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
await p.goto('https://www.jleague.jp/j1/club/', { waitUntil: 'domcontentloaded', timeout: 25000 });
await p.waitForTimeout(4000);
for (let i = 0; i < 6; i++) { await p.evaluate(() => window.scrollBy(0, 1500)); await p.waitForTimeout(400); }
const rows = await p.evaluate(() => {
  const out = new Map();
  for (const a of document.querySelectorAll('a[href*="/club/"]')) {
    const m = a.href.match(/\/club\/([a-z0-9_-]+)\/?(\?|$)/); if (!m || /^(j1|j2|j3)$/.test(m[1])) continue;
    const t = (a.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 24); const im = a.querySelector('img');
    if (!out.has(m[1]) || (t && !out.get(m[1]).t)) out.set(m[1], { slug: m[1], t, alt: im ? im.alt : '' });
  }
  return [...out.values()];
});
console.log(`J1 クラブページのリンク ${rows.length} 件`);
let got = 0;
for (const r of rows) {
  const u = `https://www.jleague.jp/image/clubs/${r.slug}.svg`;
  try {
    const res = await ctx.request.get(u, { timeout: 20000 }); const buf = await res.body();
    if (res.status() !== 200 || buf.length < 300) { console.log(`- ${r.slug}「${r.t || r.alt}」 取れない status ${res.status()} ${buf.length} bytes`); continue; }
    fs.writeFileSync(`${IMG}/${r.slug}.svg`, buf); got++;
    console.log(`- ${r.slug}「${r.t || r.alt}」 保存 ${buf.length} bytes ${u}`);
  } catch (e) { console.log(`- ${r.slug} 失敗 ${String(e).slice(0, 80)}`); }
}
console.log(`\n---\n保存 ${got} / ${rows.length}`);
await p.close().catch(() => {}); await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG="$IMG" node "$SCRIPT" > "$RDIR/.x616-res.md" 2>&1 &
PID=$!; t0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "⚠️ 200 秒で打ち切り" >> "$OUT"; break; }; sleep 3; done
[ -s "$RDIR/.x616-res.md" ] && cat "$RDIR/.x616-res.md" >> "$OUT" || echo "⚠️ 出力が空" >> "$OUT"
rm -f "$SCRIPT" "$RDIR/.x616-res.md"; head -c 300 "$OUT"; exit 0
