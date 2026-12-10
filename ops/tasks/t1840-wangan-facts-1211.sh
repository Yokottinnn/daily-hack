#!/bin/bash
# **湾岸ニュース 2026-12-11 の一次情報を読む（t1840・読むだけ・$0）。** チームラボのシャトルバス・佃島1644 アイデアラボ第3回・Wish Neon Park・
# ららぽーとのベビーフェスタ・都産技研のフェア・D.LEAGUE の PR TIMES／公式の本文と画像、東京BRTの新豊洲停留所の開設日、築地まちづくりの新着、
# DOCKSIDE SOUND GALLERY 2026 の公式を検索する。公開ページの文字と公開画像だけ。ログイン後のページは開かない。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1840"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-wangan-facts-1211.md"
DIR="$RDIR/wangan-1211"
mkdir -p "$RDIR" "$DIR"
{ echo "# 湾岸ニュース 2026-12-11 の一次情報（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.facts-$TID.mjs"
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
const t0 = Date.now();
const PAGES = [
  ['teamlab-bus', 'https://news.google.com/rss/articles/CBMiakFVX3lxTE5hU0JZNkxtbVlRdloySFFXU2tEQmw0UkVMUGdRUng3bllmeXhvX0JFRVpxNmN1NmxYME9IaC14MTVyb2IweUdpamhpclZhZFZ3bi1VS0h1ZTJQcGJPMV9sc0k2cEcyT1JtVnc?oc=5'],
  ['tsukuda-lab', 'https://news.google.com/rss/articles/CBMiakFVX3lxTFA3X3ViRDQ4TkJuVllmWUxwWmVFUXo0ekpqRGkwclFQT1NDNHNxeERSN2FyMk9HNDJsb2JqcE1aZXNKR0JMdVB6eU1JTlRIeW5sdUJIUXJMZFBEN1NNdURKQThsc1BPTlYzOHc?oc=5'],
  ['wish-neon', 'https://prtimes.jp/main/html/rd/p/000000578.000030888.html'],
  ['babyfesta', 'https://prtimes.jp/main/html/rd/p/000000715.000002198.html'],
  ['tech-fair', 'https://news.google.com/rss/articles/CBMiakFVX3lxTE9UOU9lakVuTkRxUDNaTGFKRzlkeG1nSVB4TjRaNktXOFdYUTRFcWM4cHo3aFNod203aWUwZHR2SDJRc2tpOHVMRGFBb1R0YUE3VEUtTUZUZGxwbUR3OWVKSXJlcFhQVDFrRWc?oc=5'],
  ['dleague', 'https://news.google.com/rss/articles/CBMiVkFVX3lxTE5WWHRjSkNSMlprN2V4ODk2Z3FSQWk3dndCSDhwODRhN21mS3ZQc3F0M0lYVVFBcHEzeExKUmJWUVBFM0NqWk1JU0JRbUhaUDJlRDRWYzZ3?oc=5'],
  ['brt-top', 'https://tokyo-brt.co.jp/'],
  ['brt-news', 'https://tokyo-brt.co.jp/news/'],
  ['tsukiji-news', 'https://tsukiji-machizukuri.jp/news/'],
];
const NOSAVE = ['brt-top', 'brt-news', 'tsukiji-news'];
const QUERIES = [
  ['dockside', 'DOCKSIDE SOUND GALLERY 2026 豊洲 入場無料 出演'],
  ['brt-shintoyosu', '東京BRT 新豊洲停留所 運用開始 日'],
];
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
for (const [k, q] of QUERIES) {
  console.log(`\n## 検索｜${q}`);
  try {
    await pg.goto('https://www.google.com/search?hl=ja&q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a h3')].slice(0, 8).map((h) => { const a = h.closest('a'); return { t: h.textContent.trim(), u: a ? a.href : '' }; }));
    rs.forEach((r) => console.log(`- ${r.t} → ${r.u}`));
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
let n = 0;
for (const [k, url] of PAGES) {
  console.log(`\n## ${k}｜${url}`);
  if (Date.now() - t0 > 250000) { console.log('時間切れ'); continue; }
  try {
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(3500);
    const info = await pg.evaluate(() => {
      const abs = (u) => { try { return new URL(u, location.href).href; } catch { return ''; } };
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const imgs = [...document.querySelectorAll('img')].map((i) => ({ s: abs(i.currentSrc || i.getAttribute('data-src') || i.src), a: i.alt, w: i.naturalWidth, h: i.naturalHeight }));
      return { title: document.title, text: t.slice(0, 4200), og, imgs };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log('本文:\n```\n' + info.text + '\n```');
    const cands = [...new Set([info.og, ...info.imgs.filter((i) => (i.w >= 600 && i.h >= 300) || /release_image|prcdn/.test(i.s)).map((i) => i.s)].filter(Boolean))].slice(0, 5);
    console.log('画像候補: ' + cands.join(' , '));
    if (NOSAVE.includes(k)) continue;
    for (const u of cands) {
      if (n >= 24) break;
      try {
        const rr = await ctx.request.get(u, { headers: { Referer: pg.url() }, timeout: 20000 });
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
GRAB_DIR="$DIR" run_limited 280 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
