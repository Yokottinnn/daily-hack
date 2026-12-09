#!/bin/bash
# **湾岸ニュース 2026-12-10 の一次情報と公式画像を取る（t1820・読むだけ・$0）。** 対象: AO 1 Point Slam 日本予選（有明・PR TIMES）／
# D.U.N.K. Showcase in Ariake Arena 2027／築地まちづくり（東京都・中央区）の直近のお知らせ／有明ガーデンの閉店のお知らせ。
# 公開ページの文字と公開画像だけ。ログイン後のページは開かない。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1820"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-wangan-facts-1210.md"
DIR="$RDIR/wangan-1210"
mkdir -p "$RDIR" "$DIR"
{ echo "# 湾岸ニュース 2026-12-10 の一次情報（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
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
const DIRECT = [
  ['ao', 'https://prtimes.jp/main/html/rd/p/000000032.000169317.html'],
  ['tsukiji-tmg', 'https://www.toshiseibi.metro.tokyo.lg.jp/seisaku/tsukiji'],
];
const QUERIES = [
  ['dunk', 'D.U.N.K. Showcase in Ariake Arena 2027 出演者 チケット 公式', /dunk|prtimes|ariake-arena|eplus|pia\.jp|lawson/i],
  ['tsukiji', '築地地区まちづくり事業 お知らせ 2026年12月', /metro\.tokyo\.lg\.jp|city\.chuo\.lg\.jp|prtimes/i],
  ['ariake', '有明ガーデン 閉店 2027年3月 お知らせ 店舗', /shopping-sumitomo-rd|ariake\.shopping|prtimes/i],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
const seen = new Set();
const targets = DIRECT.map(([k, u]) => { seen.add(u); return [k, u]; });
for (const [k, q, re] of QUERIES) {
  console.log(`\n## 検索｜${q}`);
  try {
    await pg.goto('https://www.google.com/search?hl=ja&q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a h3')].slice(0, 10).map((h) => { const a = h.closest('a'); return { t: h.textContent.trim(), u: a ? a.href : '' }; }));
    let n = 0;
    for (const r of rs) {
      console.log(`- ${r.t} → ${r.u}`);
      if (r.u && !seen.has(r.u) && re.test(r.u) && n < 3) { seen.add(r.u); targets.push([k, r.u]); n++; }
    }
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
let img = 0;
for (const [k, url] of targets.slice(0, 11)) {
  console.log(`\n## ${k}｜${url}`);
  if (Date.now() - t0 > 230000) { console.log('時間切れ'); continue; }
  try {
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const imgs = [...document.querySelectorAll('img')].map((i) => ({ s: i.currentSrc || i.src, w: i.naturalWidth, h: i.naturalHeight })).filter((i) => i.w >= 500 && i.h >= 300 && !/logo|icon|sprite/i.test(i.s)).slice(0, 4);
      return { title: document.title, text: t.slice(0, 5000), og, imgs };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log('本文:\n```\n' + info.text + '\n```');
    const cands = [...new Set([info.og, ...info.imgs.map((i) => i.s)].filter(Boolean))].slice(0, 4);
    for (const u of cands) {
      if (img >= 14) break;
      try {
        const rr = await ctx.request.get(u, { headers: { Referer: url }, timeout: 20000 });
        const buf = await rr.body();
        if (buf.length < 8000) continue;
        const ext = (u.split('?')[0].match(/\.(png|jpg|jpeg|gif|webp)$/i) || [, 'jpg'])[1];
        const name = `${k}-${++img}.${ext}`;
        fs.writeFileSync(path.join(DIR, name), buf);
        console.log(`- 画像 ${name}｜${buf.length} bytes｜${u}`);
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
GRAB_DIR="$DIR" run_limited 270 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
