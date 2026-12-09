#!/bin/bash
# **湾岸ニュース 2026-12-10 の公式画像を取る（t1823・取るだけ・$0）。** (1) AO 1 Point Slam 日本予選の PR TIMES リリース内の画像
# (2) 有明ガーデン公式サイトのトップ・店舗案内の画像（営業終了店舗の記事の表紙の素材）(3) 築地まちづくり事業のお知らせ（事業者サイト）の新着
# 公開ページ・公開画像だけ。ログイン後のページは開かない。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1823"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-wangan-images2-1210.md"
DIR="$RDIR/wangan-1210d"
mkdir -p "$RDIR" "$DIR"
{ echo "# 湾岸ニュース 2026-12-10 の公式画像（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.img-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const DIR = process.env.GRAB_DIR;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const PAGES = [
  ['ao', 'https://prtimes.jp/main/html/rd/p/000000032.000169317.html', /release_image|prcdn/i],
  ['ariake', 'https://ariake.shopping-sumitomo-rd.com/', /./],
  ['ariake-shop', 'https://ariake.shopping-sumitomo-rd.com/facility_notice/3066/', /./],
  ['tsukiji-news', 'https://tsukiji-machizukuri.jp/news/', /./],
];
let n = 0;
for (const [k, url, re] of PAGES) {
  console.log(`\n## ${k}｜${url}`);
  try {
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(3500);
    await pg.evaluate(() => window.scrollTo(0, document.body.scrollHeight)).catch(() => {});
    await pg.waitForTimeout(1500);
    const info = await pg.evaluate((kk) => {
      const abs = (u) => { try { return new URL(u, location.href).href; } catch { return ''; } };
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const imgs = [...document.querySelectorAll('img')].map((i) => ({ s: abs(i.currentSrc || i.getAttribute('data-src') || i.src), a: i.alt, w: i.naturalWidth, h: i.naturalHeight }));
      const text = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n').slice(0, kk === 'tsukiji-news' ? 3000 : 600);
      return { title: document.title, og, imgs, text };
    }, k);
    console.log(`HTTP ${r ? r.status() : '?'}｜題名: ${info.title}`);
    if (k === 'tsukiji-news') console.log('本文:\n```\n' + info.text + '\n```');
    console.log('画像一覧:\n' + info.imgs.filter((i) => i.s).slice(0, 60).map((i) => `- ${i.w}x${i.h}｜alt=${i.a}｜${i.s}`).join('\n'));
    if (k === 'tsukiji-news') continue;
    const cands = [...new Set([info.og, ...info.imgs.filter((i) => (i.w >= 600 && i.h >= 300) || /release_image/.test(i.s)).map((i) => i.s)].filter((u) => u && re.test(u)))].slice(0, 8);
    for (const u of cands) {
      if (n >= 18) break;
      try {
        const rr = await ctx.request.get(u, { headers: { Referer: url }, timeout: 20000 });
        const buf = await rr.body();
        if (buf.length < 8000) continue;
        const ext = (u.split('?')[0].match(/\.(png|jpg|jpeg|gif|webp)$/i) || [, 'jpg'])[1];
        const name = `${k}-${++n}.${ext}`;
        fs.writeFileSync(path.join(DIR, name), buf);
        console.log(`- 保存 ${name}｜${buf.length} bytes｜${u}`);
      } catch (e) { console.log('- 画像エラー ' + String(e).slice(0, 80)); }
    }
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
GRAB_DIR="$DIR" run_limited 240 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
