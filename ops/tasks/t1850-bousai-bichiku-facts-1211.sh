#!/bin/bash
# **備蓄（水・食料・簡易トイレ）の公式情報（t1850・読むだけ・買わない）。** 内閣府防災・防災庁・農水省「家庭備蓄ガイド」・東京都「東京備蓄ナビ」の目安と、保存水・非常食・簡易トイレのメーカー公式の仕様（本数・容量・賞味期間・回数・希望小売価格）を、直接 URL と検索で開いて本文を読む。ログインが要るページは開かない。
# 公開ページの文字だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1850"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-bousai-bichiku-facts-1211.md"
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
// [種別, 検索語]  種別 gov=公的機関のページを拾う / maker=メーカー公式を拾う
const QUERIES = [
  ['gov', '内閣府 防災 備蓄 家庭 水 1人1日3リットル 最低3日分 1週間分 簡易トイレ'],
  ['gov', '農林水産省 家庭備蓄ガイド 1週間 ローリングストック 水 食料'],
  ['gov', '東京都 東京備蓄ナビ 1人 1日 水 3リットル 簡易トイレ 1日5回'],
  ['gov', '防災庁 家庭での備蓄 目安 食料 水 トイレ'],
  ['maker', '尾西食品 アルファ米 非常食 賞味期限 5年 公式'],
  ['maker', 'セイエンタプライズ サバイバルフーズ 大缶 セット 1人 3日 公式'],
  ['maker', '保存水 5年 2L 6本 防災 公式 メーカー 賞味期間'],
  ['maker', '簡易トイレ 防災 100回分 凝固剤 公式 メーカー 1回 使用'],
];
const DIRECT = [
  'https://www.bousai.go.jp/kyoiku/keigen/bichiku/',
  'https://www.maff.go.jp/j/zyukyu/foodsecurity/guidebook_kateibichiku.html',
  'https://www.tokyo-bousai.metro.tokyo.lg.jp/bichikunavi/',
  'https://www.onisifood.com/',
  'https://www.seientp.com/',
];
const GOV = /^https?:\/\/[^/]*(\.go\.jp|\.lg\.jp|metro\.tokyo\.jp)\//;
const AGG = /amazon\.|rakuten\.|yahoo\.|kakaku\.|wikipedia|note\.com|ameblo|youtube|twitter|x\.com|instagram|facebook|togetter|hatena|pinterest|mybest|bestone|price\.com|ranking|matome|biccamera|yodobashi|joshin|monotaro|askul|lohaco/;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
const seen = new Set();
const targets = DIRECT.map((u) => { seen.add(u); return ['直接', u]; });
for (const [kind, q] of QUERIES) {
  console.log(`\n## 検索(${kind})｜${q}`);
  try {
    await pg.goto('https://www.google.com/search?hl=ja&q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2200);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a h3')].slice(0, 10).map((h) => { const a = h.closest('a'); return { t: h.textContent.trim(), u: a ? a.href : '' }; }));
    let n = 0;
    for (const r of rs) {
      console.log(`- ${r.t} → ${r.u}`);
      if (!r.u || seen.has(r.u) || n >= 2) continue;
      if (kind === 'gov' && GOV.test(r.u)) { seen.add(r.u); targets.push(['公的機関', r.u]); n++; }
      else if (kind === 'maker' && !AGG.test(r.u) && !GOV.test(r.u)) { seen.add(r.u); targets.push(['メーカー', r.u]); n++; }
    }
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
for (const [kind, url] of targets.slice(0, 20)) {
  console.log(`\n## ${kind}｜${url}`);
  if (Date.now() - t0 > 250000) { console.log('時間切れ'); continue; }
  try {
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await pg.waitForTimeout(2000);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const logos = [...document.querySelectorAll('img')].filter((i) => /logo|ロゴ/i.test((i.src || '') + (i.alt || '') + (i.className || ''))).slice(0, 3).map((i) => `${i.src}｜alt=${i.alt}｜${i.naturalWidth}x${i.naturalHeight}`);
      return { title: document.title, text: t.slice(0, 3800), og, logos };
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
run_limited 285 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
