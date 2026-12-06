#!/bin/bash
# **年賀状 3 社の料金・納期・割引のページと、日本郵便の年賀のページ候補を開いて文字を読む（t1771・読むだけ・買わない）。** 2026-12-07 blog3: 比較記事 nenga-insatsu-hayawari-2027 の事実（料金・締切・納期・日本郵便の日程）を公式で確かめるため。ログインが要るページは開かない。
# 公開ページの文字だけを読む（ログインが要るページは開かない）。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1771"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-nenga-facts2-1207.md"
mkdir -p "$RDIR"
{ echo "# 「手帳を選ぶ」の青いボタンの正体（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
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
  ['年賀状スクエア 価格表', 'https://nenga.print-netsquare.com/info/price/'],
  ['年賀状スクエア 納期・発送', 'https://nenga.print-netsquare.com/info/delivery/'],
  ['年賀状スクエア 割引', 'https://nenga.print-netsquare.com/guide/discount/'],
  ['挨拶状ドットコム 価格', 'https://nenga.aisatsujo.jp/guide/order/price.html'],
  ['挨拶状ドットコム 納期', 'https://nenga.aisatsujo.jp/guide/order/delivery_date.html'],
  ['挨拶状ドットコム 投函', 'https://nenga.aisatsujo.jp/guide/order/posting.html'],
  ['挨拶状ドットコム 宛名印刷', 'https://nenga.aisatsujo.jp/guide/address/'],
  ['Rakpo 価格', 'https://rakpo.com/price'],
  ['Rakpo 納期', 'https://rakpo.com/nouki'],
  ['日本郵便 年賀ポータル候補1', 'https://nenga.post.japanpost.jp/'],
  ['日本郵便 年賀候補2', 'https://www.post.japanpost.jp/send/nenga/'],
  ['日本郵便 年賀はがき', 'https://www.post.japanpost.jp/nenga/index.html'],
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
      const links = [...document.querySelectorAll('a[href]')].filter((a) => /料金|価格|納期|締切|締め切り|スケジュール|送料|宛名|割引|早割|お届け|投函|引受|配達|いつまで/.test(a.textContent || '')).slice(0, 18).map((a) => `${(a.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 40)} → ${a.href}`);
      return { title: document.title, text: t.slice(0, 4500), og, logos, links };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log(`og:image: ${info.og || '—'}`);
    console.log(`ロゴ候補:\n${info.logos.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log(`料金・日程のリンク:\n${info.links.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log('本文（先頭 4500 字）:\n```\n' + info.text + '\n```');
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
