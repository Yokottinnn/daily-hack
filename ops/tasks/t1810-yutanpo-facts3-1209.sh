#!/bin/bash
# **充電式（蓄熱式）湯たんぽの公式情報 3 回目（t1810・読むだけ・買わない）。** t1791 は一般的な低温やけど・レンジ式の注意しか取れなかったため、(1) 消費者庁 2020-12 の充電式の注意喚起・経産省のリコール一覧・BRUNO の回収告知・recall.caa.go.jp を直接開き、(2) 山善（YAMAZEN BOOK）・スリーアップ・Style+ の公式ページを検索で拾って本文を読む。ログインが要るページは開かない。
# 公開ページの文字だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1810"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-yutanpo-facts3-1209.md"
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
  '消費者庁 ゆたんぽ 充電式 注意喚起 2020 破裂 発火',
  '山善 YAMAZEN BOOK 蓄熱式湯たんぽ YTY-S401H 仕様',
  '山善 蓄熱式 湯たんぽ YTS-M402 蓄熱時間 連続使用',
  'スリーアップ 蓄熱式エコ湯たんぽ ぬくぬく 取扱説明書 注意',
];
const DIRECT = [
  'https://www.meti.go.jp/product_safety/recall/hoken_3.html',
  'https://bruno-inc.com/?pg=news_detail&am=2358',
  'https://www.recall.caa.go.jp/result/detail.php?rcl=00000026517&screenkbn=06',
  'https://www.sankei.com/article/20201217-CNG624Y67VLR7BWNZSOIBYMZTA/',
];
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
      if (/^https?:\/\/[^/]*(caa\.go\.jp|nite\.go\.jp|meti\.go\.jp|kokusen\.go\.jp)\//.test(r.u)) { seen.add(r.u); targets.push(['公的機関', r.u]); }
      else if (qi >= 1 && /yamazen|yamazen-book|three-up|stylet|style-plus/.test(r.u) && targets.filter((x) => x[0] === 'メーカー').length < 6) { seen.add(r.u); targets.push(['メーカー', r.u]); }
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
