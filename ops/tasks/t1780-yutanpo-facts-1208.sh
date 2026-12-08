#!/bin/bash
# **充電式（蓄熱式）湯たんぽの公式ページと一次情報（消費者庁・NITE・メーカーの仕様：充電時間・使用時間・表面温度・安全装置・保証）を開いて文字を読む（t1780・読むだけ・買わない）。** 2026-12-08 blog3: 比較記事「充電式（蓄熱式）湯たんぽは危ない？」の事実を公式で確かめるため（クラウドからはメーカー公式が取れず、通販ページしか見えない）。楽天・Yahoo! の検索で上位の製品名とメーカー名も拾う。ログインが要るページは開かない。
# 公開ページの文字だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1780"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-yutanpo-facts-1208.md"
mkdir -p "$RDIR"
{ echo "# 非金属タイヤチェーン公式ページ（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-amz-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
// [id, 店, 検索語, 既存の ASIN]
const URLS = [
  ['消費者庁 ゆたんぽ注意', 'https://www.caa.go.jp/policies/policy/consumer_safety/caution/caution_045/'],
  ['消費者庁 リコール情報', 'https://www.recall.caa.go.jp/'],
  ['NITE 湯たんぽ 事故', 'https://www.nite.go.jp/jiko/chuikanki/press/index.html'],
  ['マイナビおすすめナビ 充電式湯たんぽ', 'https://osusume.mynavi.jp/articles/6775/'],
  ['楽天 検索 充電式湯たんぽ', 'https://search.rakuten.co.jp/search/mall/%E5%85%85%E9%9B%BB%E5%BC%8F%E6%B9%AF%E3%81%9F%E3%82%93%E3%81%BD/'],
  ['Yahoo! 検索 充電式湯たんぽ', 'https://shopping.yahoo.co.jp/search?p=%E5%85%85%E9%9B%BB%E5%BC%8F%E6%B9%AF%E3%81%9F%E3%82%93%E3%81%BD'],
  ['楽天 商品 参考1', 'https://item.rakuten.co.jp/futurebox/fb-gds-0107/'],
  ['楽天 商品 参考2', 'https://item.rakuten.co.jp/itemjapan/cy-n10s/'],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
for (const [name, url] of URLS) {
  console.log(`\n## ${name}｜${url}`);
  if (Date.now() - t0 > 230000) { console.log('時間切れ'); continue; }
  try {
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(3000);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const logos = [...document.querySelectorAll('img')].filter((i) => /logo|ロゴ/i.test((i.src || '') + (i.alt || '') + (i.className || ''))).slice(0, 5).map((i) => `${i.src}｜alt=${i.alt}｜${i.naturalWidth}x${i.naturalHeight}`);
      const links = [...document.querySelectorAll('a[href]')].filter((a) => /湯たんぽ|ゆたんぽ|蓄熱|取扱説明|公式|メーカー/.test(a.textContent || '')).slice(0, 18).map((a) => `${(a.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 40)} → ${a.href}`);
      return { title: document.title, text: t.slice(0, 5500), og, logos, links };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log(`og:image: ${info.og || '—'}`);
    console.log(`ロゴ候補:\n${info.logos.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log(`料金・日程のリンク:\n${info.links.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log('本文（先頭 5500 字）:\n```\n' + info.text + '\n```');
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
run_limited 270 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
