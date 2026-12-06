#!/bin/bash
# x614（2026-12-06・取得のみ・$0）: Jリーグ観客動員の X 画像（レビューのコメント「チームのロゴも入れて」）に使う、J1 クラブのエンブレムを Jリーグ公式のクラブページから取る。
# 商標・識別目的で使う（CLAUDE.md 最上位ルール 17）。改変しない。取得元 URL をレポートに残す。画像は $OPS_REPORT_DIR/x614/ に置く。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x614-fetch-jleague-logos.md"; IMG="$RDIR/x614"; mkdir -p "$IMG"
PWDIR=""; for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
PORT="${CDP_PORT:-18810}"
{ echo "# Jリーグ公式のクラブページからエンブレムを取る（$(date '+%Y-%m-%d %H:%M') JST・\$0）"; echo; } > "$OUT"
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
SCRIPT="$RDIR/.x614.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
import fs from 'node:fs';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const IMG = process.env.IMG;
const WANT = { urawa: '浦和', nagoya: '名古屋', fctokyo: 'FC東京', gosaka: 'ガンバ大阪', kashima: '鹿島', hiroshima: '広島', kyoto: '京都', machida: '町田', okayama: '岡山', niigata: '新潟' };
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
await p.goto('https://www.jleague.jp/club/', { waitUntil: 'domcontentloaded', timeout: 25000 });
await p.waitForTimeout(3500);
const links = await p.evaluate(() => [...document.querySelectorAll('a[href*="/club/"]')].map(a => ({ href: a.href, text: (a.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 40), img: (a.querySelector('img') || {}).src || '', alt: (a.querySelector('img') || {}).alt || '' })));
console.log(`クラブ一覧のリンク ${links.length} 件（先頭 6）`); links.slice(0, 6).forEach(l => console.log('  - ' + JSON.stringify(l).slice(0, 220)));
let got = 0;
for (const [key, kw] of Object.entries(WANT)) {
  const hit = links.find(l => (l.text + l.alt).includes(kw) && /\/club\/[a-z0-9_-]+\/?$/.test(l.href)) || links.find(l => (l.text + l.alt).includes(kw));
  console.log(`\n### ${key}（${kw}）`);
  if (!hit) { console.log('- 一覧に見つからない'); continue; }
  console.log(`- ページ ${hit.href} ／ 一覧の画像 ${hit.img}`);
  let src = hit.img;
  try {
    const q = await ctx.newPage(); await q.goto(hit.href, { waitUntil: 'domcontentloaded', timeout: 25000 }); await q.waitForTimeout(2500);
    const cands = await q.evaluate(() => [...document.querySelectorAll('img')].map(i => ({ src: i.currentSrc || i.src, alt: i.alt || '', w: i.naturalWidth, h: i.naturalHeight })).filter(i => /emblem|logo/i.test(i.src + i.alt) && i.w >= 80).slice(0, 6));
    console.log('- ページ内の候補 ' + cands.map(c => `${c.w}x${c.h} ${c.src}`).join(' | ').slice(0, 400));
    if (cands.length) src = cands.sort((a, c) => c.w - a.w)[0].src;
    await q.close();
  } catch (e) { console.log('- ページ読み込み失敗 ' + String(e).slice(0, 100)); }
  if (!src) { console.log('- 画像の URL が無い'); continue; }
  try {
    const r = await ctx.request.get(src, { timeout: 20000 });
    const buf = await r.body(); const ext = (src.split('?')[0].match(/\.(png|jpg|jpeg|svg|webp)$/i) || ['', 'png'])[1].toLowerCase();
    if (buf.length < 1500) { console.log(`- 小さすぎる ${buf.length} bytes ${src}`); continue; }
    fs.writeFileSync(`${IMG}/${key}.${ext}`, buf); got++;
    console.log(`- 保存 ${key}.${ext}（${buf.length} bytes）取得元 ${src}`);
  } catch (e) { console.log('- 取得失敗 ' + String(e).slice(0, 100)); }
}
console.log(`\n---\n保存 ${got} / ${Object.keys(WANT).length}`);
await p.close().catch(() => {}); await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG="$IMG" node "$SCRIPT" > "$RDIR/.x614-res.md" 2>&1 &
PID=$!; t0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "⚠️ 200 秒で打ち切り" >> "$OUT"; break; }; sleep 3; done
[ -s "$RDIR/.x614-res.md" ] && cat "$RDIR/.x614-res.md" >> "$OUT" || echo "⚠️ 出力が空" >> "$OUT"
rm -f "$SCRIPT" "$RDIR/.x614-res.md"; ls -la "$IMG" | head -14 >> "$OUT"
head -c 300 "$OUT"; exit 0
