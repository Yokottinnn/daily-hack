#!/bin/bash
# **楽天ふるさと納税のおせち返礼品の締め切り・お届け日・寄付額を読む（t1800・読むだけ・申込まない）。** 記事 furusato-osechi-shimekiri-2026 の材料。公開ページの文字だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1800"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-furusato-osechi-facts-1209.md"
mkdir -p "$RDIR"
{ echo "# 楽天ふるさと納税 おせち返礼品の事実（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.furusato-osechi-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
const grab = (re, text, n) => { const out = []; for (const line of text.split('\n')) { if (re.test(line) && line.trim().length < 220) out.push(line.trim()); if (out.length >= n) break; } return out; };
// 1) 特集・案内ページ
const SPECIAL = [
  'https://event.rakuten.co.jp/furusato/special/osechi/',
  'https://event.rakuten.co.jp/furusato/special/yearend/',
  'https://event.rakuten.co.jp/furusato/special/yearend-delivery/',
  'https://event.rakuten.co.jp/furusato/faq/',
];
for (const u of SPECIAL) {
  console.log(`\n## 特集｜${u}`);
  try {
    const r = await pg.goto(u, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => ({ title: document.title, text: (document.body.innerText || '').replace(/\n{3,}/g, '\n\n'), og: (document.querySelector('meta[property="og:image"]') || {}).content || '' }));
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}｜og:image: ${info.og || '—'}`);
    const hits = grab(/(おせち|お節|年内|12月|締|期限|お届け|発送|銀行振込)/, info.text, 40);
    console.log('関係する行:\n```\n' + hits.join('\n') + '\n```');
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
// 2) 検索（楽天市場の検索結果から ふるさと納税の返礼品 /f\d{6}-… を拾う）
const links = new Map();
const SEARCHES = [
  'https://search.rakuten.co.jp/search/mall/%E3%81%8A%E3%81%9B%E3%81%A1+%E3%81%B5%E3%82%8B%E3%81%95%E3%81%A8%E7%B4%8D%E7%A8%8E/',
  'https://search.rakuten.co.jp/search/mall/%E3%81%8A%E3%81%9B%E3%81%A1+%E3%81%B5%E3%82%8B%E3%81%95%E3%81%A8%E7%B4%8D%E7%A8%8E+2027/',
  'https://search.rakuten.co.jp/search/mall/%E3%81%8A%E3%81%9B%E3%81%A1+%E3%81%B5%E3%82%8B%E3%81%95%E3%81%A8%E7%B4%8D%E7%A8%8E+%E5%B9%B4%E5%86%85%E9%85%8D%E9%80%81/',
];
for (const s of SEARCHES) {
  console.log(`\n## 検索｜${s}`);
  try {
    await pg.goto(s, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(3000);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a[href]')].map((a) => ({ u: a.href })));
    let n = 0;
    for (const r of rs) {
      const m = r.u.match(/^https?:\/\/item\.rakuten\.co\.jp\/(f\d{6}-[a-z0-9-]+)\/([^/?#]+)/i);
      if (m && !links.has(m[1] + '/' + m[2])) { links.set(m[1] + '/' + m[2], r.u.split('?')[0]); n++; }
    }
    console.log(`返礼品らしいリンク ${n} 件（累計 ${links.size}）`);
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
}
// 3) 商品ページ
let i = 0;
for (const [, u] of links) {
  if (i >= 16 || Date.now() - t0 > 230000) break;
  i++;
  console.log(`\n## 返礼品 ${i}｜${u}`);
  try {
    const r = await pg.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await pg.waitForTimeout(2000);
    const info = await pg.evaluate(() => ({ title: document.title, text: (document.body.innerText || '').replace(/\n{3,}/g, '\n\n'), og: (document.querySelector('meta[property="og:image"]') || {}).content || '' }));
    console.log(`HTTP ${r ? r.status() : '?'}｜題名: ${info.title}｜og:image: ${info.og || '—'}`);
    const hits = grab(/(寄付金額|寄附金額|円|受付|締切|締め切り|期限|お届け|発送|配送|容量|内容量|段|人前|冷凍|冷蔵|自治体)/, info.text, 45);
    console.log('関係する行:\n```\n' + hits.join('\n') + '\n```');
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
