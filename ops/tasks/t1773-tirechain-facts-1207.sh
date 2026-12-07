#!/bin/bash
# **非金属タイヤチェーン各社の公式ページ（取付方法・ジャッキアップの要否・速度制限・JASAA 認定・適合・保証）を開いて文字を読む（t1773・読むだけ・買わない）。** 2026-12-07 blog3: 比較記事「非金属タイヤチェーンは本当に簡単に付けられる？」の事実を公式で確かめるため（クラウドからは カーメイト クイックイージーの LP しか取れず、ソフト99・コイズミ・コーニック・アイコは未取得）。ログインが要るページは開かない。
# 公開ページの文字だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1773"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-tirechain-facts-1207.md"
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
  ['カーメイト クイックイージー', 'https://lps.carmate.co.jp/lp/biathlon/quickeasy/'],
  ['カーメイト イージーフィット', 'https://lps.carmate.co.jp/lp/biathlon/easyfit/'],
  ['カーメイト セルフィット（回収）', 'https://lps.carmate.co.jp/lp/biathlon/selfit-20250301/'],
  ['カーメイト 公式ストア QE10', 'https://item.rakuten.co.jp/carmate/qe10/'],
  ['ソフト99 製品トップ', 'https://www.soft99.co.jp/products/'],
  ['ソフト99 ショップ 救急隊ネット', 'https://www.soft99shop.com/Page/Feature/blog20171209.aspx'],
  ['コイズミ トップ', 'https://www.koizumi-jp.com/'],
  ['コイズミ イエティ 候補', 'https://www.yeti-snow.jp/'],
  ['KONIG 日本', 'https://www.konig.jp/'],
  ['アイコ トップ', 'https://www.aiko-jp.com/'],
  ['JASAA 認定品メーカー', 'https://www.jasaa.jp/maker.html'],
  ['国交省 チェーン規制', 'https://www.mlit.go.jp/road/bosai/fuyumichi/tirechains.html'],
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
      const links = [...document.querySelectorAll('a[href]')].filter((a) => /チェーン|非金属|救急隊|イエティ|スノーネット|RESISTO|適合|取扱説明|ジャッキ/.test(a.textContent || '')).slice(0, 18).map((a) => `${(a.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 40)} → ${a.href}`);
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
