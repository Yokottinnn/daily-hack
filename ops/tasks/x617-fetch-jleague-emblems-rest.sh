#!/bin/bash
# x617（2026-12-06・取得のみ・$0）: Jリーグ公式のエンブレム（https://www.jleague.jp/image/clubs/<クラブ>.svg）を 404 だったクラブの場所を探すぶん取る。x615 で浦和の場所を確かめた。
# 商標・識別目的で使う（最上位ルール 17）。改変しない。画像は $OPS_REPORT_DIR/x617/ に置く。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x617-fetch-jleague-emblems.md"; IMG="$RDIR/x617"; mkdir -p "$IMG"
PWDIR=""; for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
PORT="${CDP_PORT:-18810}"
{ echo "# Jリーグ公式のエンブレム（先の取得で 404 だった 6 クラブ）を、クラブページの画像から取る（$(date '+%Y-%m-%d %H:%M') JST・\$0）"; echo; } > "$OUT"
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
SCRIPT="$RDIR/.x617.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
import fs from 'node:fs';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const IMG = process.env.IMG;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
let got = 0;
for (const slug of ['ftokyo','tokyov','kawasakif','yokohamafm','gosaka','cosaka']) {
  console.log(`\n### ${slug}`);
  try {
    const q = await ctx.newPage(); await q.goto(`https://www.jleague.jp/club/${slug}/`, { waitUntil: 'domcontentloaded', timeout: 25000 }); await q.waitForTimeout(3000);
    const em = await q.evaluate(() => [...document.querySelectorAll('img')].filter(i => /エンブレム/.test(i.alt) || /\/image\/clubs\//.test(i.src)).map(i => ({ s: i.currentSrc || i.src, a: i.alt })).slice(0, 3));
    console.log('- ' + JSON.stringify(em).slice(0, 300));
    await q.close();
    const hit = em.find(e => /\/image\/clubs\//.test(e.s)) || em[0];
    if (!hit) { console.log('- エンブレムが見つからない'); continue; }
    const res = await ctx.request.get(hit.s, { timeout: 20000 }); const buf = await res.body();
    if (res.status() !== 200 || buf.length < 300) { console.log(`- 取れない status ${res.status()} ${hit.s}`); continue; }
    const ext = (hit.s.split('?')[0].match(/\.(svg|png|webp|jpg)$/i) || ['', 'svg'])[1];
    fs.writeFileSync(`${IMG}/${slug}.${ext}`, buf); got++;
    console.log(`- 保存 ${slug}.${ext} ${buf.length} bytes ${hit.s}`);
  } catch (e) { console.log('- 失敗 ' + String(e).slice(0, 100)); }
}
const rows = [1,2,3,4,5,6];
console.log(`\n---\n保存 ${got} / ${rows.length}`);
await p.close().catch(() => {}); await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG="$IMG" node "$SCRIPT" > "$RDIR/.x617-res.md" 2>&1 &
PID=$!; t0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "⚠️ 200 秒で打ち切り" >> "$OUT"; break; }; sleep 3; done
[ -s "$RDIR/.x617-res.md" ] && cat "$RDIR/.x617-res.md" >> "$OUT" || echo "⚠️ 出力が空" >> "$OUT"
rm -f "$SCRIPT" "$RDIR/.x617-res.md"; head -c 300 "$OUT"; exit 0
