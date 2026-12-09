#!/bin/bash
# **湾岸ニュース 2026-12-10 の一次情報 2 回目（t1821・読むだけ・$0）。** t1820 で足りなかった分:
# (1) D.U.N.K. Showcase in Ariake Arena 2027 の出演者の公式の発表（公式サイト・公式 X・SKY-HI 公式）とチケットの案内
# (2) AO 1 Point Slam 日本予選の特設ページと日本テニス協会（JTA）のロゴ・PR TIMES のリリース画像
# (3) 中央区の築地まちづくり協議会の資料 PDF（2026-12-04）を保存する（クラウドで読む）
# 公開ページの文字と公開ファイルだけ。ログイン後のページは開かない。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1821"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-wangan-facts2-1210.md"
DIR="$RDIR/wangan-1210b"
mkdir -p "$RDIR" "$DIR"
{ echo "# 湾岸ニュース 2026-12-10 の一次情報 2（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.facts2-$TID.mjs"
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
// 1. ファイルをそのまま保存（PDF・ロゴ）
const FILES = [
  ['chuo-1204.pdf', 'https://www.city.chuo.lg.jp/documents/18249/261204siryou1.pdf', 'https://www.city.chuo.lg.jp/'],
];
for (const [name, url, ref] of FILES) {
  try {
    const r = await ctx.request.get(url, { headers: { Referer: ref }, timeout: 30000 });
    const buf = await r.body();
    fs.writeFileSync(path.join(DIR, name), buf);
    console.log(`- ${name}｜HTTP ${r.status()}｜${buf.length} bytes｜${url}`);
  } catch (e) { console.log(`- ${name}｜エラー ${String(e).slice(0, 160)}`); }
}
// 2. ページを読む
const PAGES = [
  ['dunk-top', 'https://dunk.dance/'],
  ['skyhi', 'https://skyhi.tokyo/news/2204'],
  ['dunk-x', 'https://x.com/dunk_dance'],
  ['jta-special', 'https://ao-1-point-slam-japan-1.jimdosite.com/'],
  ['jta-top', 'https://www.jta-tennis.or.jp/'],
];
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
// 検索（ナタリーの記事・公式 X の 12/8 の投稿・チケット）
const QUERIES = [
  ['natalie', 'ナタリー D.U.N.K. Showcase Ayumu Imazu MAZZEL ONE OR EIGHT 龍宮城 有明アリーナ 出演', /natalie\.mu/i],
  ['dunk-ticket', 'D.U.N.K. Showcase in Ariake Arena 2027 チケット 先行 受付 日程', /dunk\.dance|natalie\.mu|skyhi\.tokyo|eplus|pia\.jp/i],
];
for (const [k, q, re] of QUERIES) {
  console.log(`\n## 検索｜${q}`);
  try {
    await pg.goto('https://www.google.com/search?hl=ja&q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a h3')].slice(0, 10).map((h) => { const a = h.closest('a'); return { t: h.textContent.trim(), u: a ? a.href : '' }; }));
    let n = 0;
    for (const r of rs) {
      console.log(`- ${r.t} → ${r.u}`);
      if (r.u && re.test(r.u) && n < 2 && !PAGES.some((p) => p[1] === r.u)) { PAGES.push([k, r.u]); n++; }
    }
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
let img = 0;
for (const [k, url] of PAGES) {
  console.log(`\n## ${k}｜${url}`);
  if (Date.now() - t0 > 230000) { console.log('時間切れ'); continue; }
  try {
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(3000);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const imgs = [...document.querySelectorAll('img')].map((i) => ({ s: i.currentSrc || i.src, a: i.alt, w: i.naturalWidth, h: i.naturalHeight }));
      const logos = imgs.filter((i) => /logo|ロゴ/i.test(i.s + i.a)).slice(0, 3);
      const big = imgs.filter((i) => i.w >= 500 && i.h >= 300 && !/logo|icon|sprite/i.test(i.s)).slice(0, 3);
      const alts = imgs.map((i) => i.a).filter(Boolean).slice(0, 40);
      return { title: document.title, text: t.slice(0, 4500), og, logos, big, alts };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log('画像の alt: ' + info.alts.join(' / '));
    console.log('本文:\n```\n' + info.text + '\n```');
    const cands = [...new Set([info.og, ...info.logos.map((i) => i.s), ...info.big.map((i) => i.s)].filter(Boolean))].slice(0, 4);
    for (const u of cands) {
      if (img >= 10) break;
      try {
        const rr = await ctx.request.get(u, { headers: { Referer: url }, timeout: 20000 });
        const buf = await rr.body();
        if (buf.length < 3000) continue;
        const ext = (u.split('?')[0].match(/\.(png|jpg|jpeg|gif|webp|svg)$/i) || [, 'jpg'])[1];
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
