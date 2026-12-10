#!/bin/bash
# **湾岸ニュース 2026-12-11 の一次情報 2 回目（t1841・読むだけ・$0）。** チームラボプラネッツのシャトルバス・FLEXOUND豊洲のゴジラ上映会・D.LEAGUE ROUND.5・東京BRT新豊洲停留所の開設日を、検索で出た公式・PR TIMES・東京都の本文と画像で確かめる。
# 公開ページの文字と公開画像だけ。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1841"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-wangan-facts2-1211.md"
DIR="$RDIR/wangan-1211b"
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
  ['metro-brt', 'https://www.metro.tokyo.lg.jp/information/press/2026/11/2026111814'],
  ['yahoo-brt', 'https://news.yahoo.co.jp/articles/123f4aebffab8da9ff70465d2cd4abac51642a3c'],
];
const NOSAVE = ['metro-brt', 'yahoo-brt'];
const QUERIES = [
  ['teamlab-bus', 'チームラボプラネッツ TOKYO 有明ガーデン 東京駅 無料シャトルバス 運行開始 PR TIMES', /prtimes\.jp|teamlab\.art|ariake\.shopping/],
  ['godzilla', 'FLEXOUND豊洲 ゴジラ-0.0 音 解説付き上映会 ユナイテッド・シネマ豊洲', /prtimes\.jp|unitedcinemas\.jp|moviewalker/],
  ['dleague', '第一生命 D.LEAGUE 26-27 SEASON ROUND.5 日程 会場 有明', /d-league\.com|prtimes\.jp|ariake-arena|toyota-arena/],
];
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
for (const [k, q, re] of QUERIES) {
  console.log(`\n## 検索｜${q}`);
  try {
    await pg.goto('https://www.google.com/search?hl=ja&q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a h3')].slice(0, 8).map((h) => { const a = h.closest('a'); return { t: h.textContent.trim(), u: a ? a.href : '' }; }));
    rs.forEach((r) => console.log(`- ${r.t} → ${r.u}`));
    const hit = rs.find((r) => re.test(r.u)); if (hit) PAGES.push([k, hit.u]);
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
