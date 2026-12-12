#!/bin/bash
# **湾岸ニュース 12/9〜12/12 の記事に置くロゴを、公式サイトからブランド名で探す（t1897・読むだけ・ログインしない）。** テレビ朝日・ダーツライブ（SUPER DARTS）・CLAN QUEEN・乃木坂46・ニード（江戸八角箸・佃島1644）。各公式のトップを開き、ロゴ候補（logo を含む img の住所・alt・大きさ）を出す。商標なので改変せず、取得元と日付を残す（取る・採るのはクラウド側）。
# 公開ページの文字だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1897"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-wangan-logos-1212.md"
mkdir -p "$RDIR"
{ echo "# 充電式湯たんぽの一次情報 2（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-yutanpo-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const QUERIES = [
  'テレビ朝日 公式 ロゴ',
  'ダーツライブ 公式サイト SUPER DARTS',
  'CLAN QUEEN 公式サイト',
  '乃木坂46 公式サイト',
  'ニード 江戸八角箸 佃島1644 公式',
];
const DIRECT = ['https://www.tv-asahi.co.jp/', 'https://www.nogizaka46.com/'];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
const seen = new Set();
const targets = DIRECT.map((u) => { seen.add(u); return ['直接', u]; });
for (let qi = 0; qi < QUERIES.length; qi++) {
  const q = QUERIES[qi];
  console.log(`\n## 検索｜${q}`);
  try {
    await pg.goto('https://www.google.com/search?hl=ja&q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a h3')].slice(0, 10).map((h) => { const a = h.closest('a'); return { t: h.textContent.trim(), u: a ? a.href : '' }; }));
    for (const r of rs) {
      console.log(`- ${r.t} → ${r.u}`);
      if (!r.u || seen.has(r.u)) continue;
      if (/tv-asahi\.co\.jp|dartslive\.com|clan-queen|clanqueen|nogizaka46\.com|edohakkaku|tsukudajima|need-|\.co\.jp\/$/i.test(r.u) && !/google\.|youtube\.|x\.com|prtimes|wikipedia|amazon|rakuten|note\.com|oricon/i.test(r.u) && targets.length < 12) { seen.add(r.u); targets.push(['公式', r.u]); }
    }
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
for (const [kind, url] of targets.slice(0, 12)) {
  console.log(`\n## ${kind}｜${url}`);
  if (Date.now() - t0 > 240000) { console.log('時間切れ'); continue; }
  try {
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const logos = [...document.querySelectorAll('img')].filter((i) => /logo|ロゴ/i.test((i.src || '') + (i.alt || '') + (i.className || ''))).slice(0, 4).map((i) => `${i.src}｜alt=${i.alt}｜${i.naturalWidth}x${i.naturalHeight}`);
      return { title: document.title, text: t.slice(0, 4500), og, logos };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log(`og:image: ${info.og || '—'}`);
    console.log(`ロゴ候補:\n${info.logos.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log('本文:\n```\n' + info.text + '\n```');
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
run_limited 280 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
