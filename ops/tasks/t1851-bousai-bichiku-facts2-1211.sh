#!/bin/bash
# **備蓄（水・食料・簡易トイレ）の公式情報（t1851・読むだけ・買わない）。** 内閣府防災・防災庁・農水省「家庭備蓄ガイド」・東京都「東京備蓄ナビ」の目安と、保存水・非常食・簡易トイレのメーカー公式の仕様（本数・容量・賞味期間・回数・希望小売価格）を、直接 URL と検索で開いて本文を読む。ログインが要るページは開かない。
# 公開ページの文字だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1851"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-bousai-bichiku-facts2-1211.md"
mkdir -p "$RDIR"
{ echo "# 備蓄の一次情報（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-bousai-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const TARGETS = [
  ['公的機関', 'https://www.bousai.go.jp/juyou/emergency_request.html'],
  ['公的機関', 'https://www.maff.go.jp/j/zyukyu/foodstock/chapter02.html'],
  ['公的機関', 'https://www.maff.go.jp/j/zyukyu/foodstock/guidebook.html'],
  ['公的機関', 'https://www.maff.go.jp/j/pr/aff/2603/spe1_01.html'],
  ['公的機関', 'https://www.gov-online.go.jp/article/202103/entry-10236.html'],
  ['メーカー', 'https://www.onisifoods.co.jp/products/spec.html'],
  ['メーカー', 'https://www.onisifoods.co.jp/products/list.html'],
  ['メーカー', 'https://www.sei-inc.co.jp/product'],
  ['メーカー', 'https://www.sei-inc.co.jp/lineup'],
  ['メーカー', 'https://www.seishop.jp/survivalfoods/sf/10/'],
  ['メーカー', 'https://www.fujimineral.jp/products/hijou/lineup.html'],
  ['メーカー', 'https://shop.fujimineral.jp/c/save/810'],
  ['メーカー', 'https://kokubo.co.jp/goods/km-485.html'],
  ['メーカー', 'https://www.irisohyama.co.jp/products/tool-diy-material/emergency-supplies/emergency-supplies-separately/portable-toilets-and-mobile-toilets/'],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const t0 = Date.now();
for (const [kind, url] of TARGETS) {
  console.log(`\n## ${kind}｜${url}`);
  if (Date.now() - t0 > 250000) { console.log('時間切れ'); continue; }
  const pg = await ctx.newPage();
  try {
    await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const pdfs = [...document.querySelectorAll('a[href$=".pdf"]')].slice(0, 8).map((a) => a.href + '｜' + (a.textContent || '').trim().slice(0, 40));
      const logos = [...document.querySelectorAll('img')].filter((i) => /logo|ロゴ/i.test((i.src || '') + (i.alt || '') + (i.className || ''))).slice(0, 3).map((i) => `${i.src}｜alt=${i.alt}｜${i.naturalWidth}x${i.naturalHeight}`);
      return { title: document.title, text: t.slice(0, 4500), og, logos, pdfs };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log(`og:image: ${info.og || '—'}`);
    console.log(`ロゴ候補:\n${info.logos.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log(`PDF:\n${info.pdfs.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log('本文:\n```\n' + info.text + '\n```');
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
  await pg.close().catch(() => {});
  await new Promise((r) => setTimeout(r, 1500));
}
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
run_limited 285 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
