#!/bin/bash
# x615（2026-12-06・取得のみ・$0）: Jリーグ観客動員の X 画像（レビューのコメント「チームのロゴも入れて」）に使う、J1 クラブのエンブレムを Jリーグ公式のクラブページから取る。
# 商標・識別目的で使う（CLAUDE.md 最上位ルール 17）。改変しない。取得元 URL をレポートに残す。画像は $OPS_REPORT_DIR/x615/ に置く。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x615-fetch-jleague-logos.md"; IMG="$RDIR/x615"; mkdir -p "$IMG"
PWDIR=""; for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
PORT="${CDP_PORT:-18810}"
{ echo "# Jリーグ公式のクラブページの構造を読む（エンブレムの場所）（$(date '+%Y-%m-%d %H:%M') JST・\$0）"; echo; } > "$OUT"
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
SCRIPT="$RDIR/.x615.mjs"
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
const dump = async (url) => {
  console.log(`\n### 構造を読む ${url}`);
  const q = await ctx.newPage(); await q.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 }); await q.waitForTimeout(3500);
  for (let i = 0; i < 4; i++) { await q.evaluate(() => window.scrollBy(0, 1500)); await q.waitForTimeout(400); }
  const info = await q.evaluate(() => {
    const og = [...document.querySelectorAll('meta[property="og:image"],link[rel*="icon"]')].map(m => m.content || m.href);
    const imgs = [...document.querySelectorAll('img')].map(i => ({ s: i.currentSrc || i.src, d: i.getAttribute('data-src') || '', a: i.alt || '', w: i.naturalWidth })).filter(i => i.s || i.d).slice(0, 40);
    const bgs = [...document.querySelectorAll('*')].map(e => getComputedStyle(e).backgroundImage).filter(v => v && v !== 'none' && /emblem|logo|club/i.test(v)).slice(0, 10);
    const links = [...document.querySelectorAll('a[href*="/club/"]')].map(a => a.href + ' ' + (a.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 20)).slice(0, 30);
    return { og, imgs, bgs, links };
  });
  console.log('- og/icon: ' + info.og.join(' | ').slice(0, 500));
  console.log('- 背景画像: ' + info.bgs.join(' | ').slice(0, 400));
  info.imgs.forEach(i => console.log(`  - ${i.w} alt「${i.a}」 ${i.s.slice(0, 140)} ${i.d ? 'data-src=' + i.d.slice(0, 100) : ''}`));
  info.links.slice(0, 24).forEach(l => console.log('  → ' + l));
  await q.close();
};
await dump('https://www.jleague.jp/club/urawa/');
await dump('https://www.jleague.jp/j1/club/');
console.log(`\n---\n保存 ${got} / ${Object.keys(WANT).length}`);
await p.close().catch(() => {}); await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" IMG="$IMG" node "$SCRIPT" > "$RDIR/.x615-res.md" 2>&1 &
PID=$!; t0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "⚠️ 200 秒で打ち切り" >> "$OUT"; break; }; sleep 3; done
[ -s "$RDIR/.x615-res.md" ] && cat "$RDIR/.x615-res.md" >> "$OUT" || echo "⚠️ 出力が空" >> "$OUT"
rm -f "$SCRIPT" "$RDIR/.x615-res.md"; ls -la "$IMG" | head -14 >> "$OUT"
head -c 300 "$OUT"; exit 0
