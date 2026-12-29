#!/bin/bash
# **豊洲市場（東京都中央卸売市場）の公式ページから、年末年始の休市日・初市（初競り）の案内を Chrome で読む（t1920・読むだけ・ログインしない・$0）。**
# アドレスは検索で確認できた toyosu-market.or.jp（市場 NEWS・休開市日カレンダーが載っている）。トップから「休開市・年末年始・初市・カレンダー」のリンクを最大 5 本たどる。
# curl では 503 だったため Chrome（CDP）で開く。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1920"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-toyosu-market-official-1229.md"
mkdir -p "$RDIR"
{ echo "# 豊洲市場の公式ページ（年末年始・初市）（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.toyosu-$TID.mjs"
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
const t0 = Date.now();
const KEY = /休開市|年末年始|初市|初競り|カレンダー|休市/;
const LINE = /2027|令和9|1月[0-9０-９]+日|休市|開市|初市|初競り|セリ|見学/;
async function readPage(url) {
  const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
  await pg.waitForTimeout(2500);
  const title = await pg.title();
  const lines = await pg.evaluate((src) => { const re = new RegExp(src); return document.body.innerText.split('\n').map((x) => x.trim()).filter((x) => x && re.test(x)).slice(0, 18); }, LINE.source);
  console.log(`## ${url}\n- HTTP ${r ? r.status() : '?'}・題名: ${title}`);
  for (const l of lines) console.log(`  - ${l.slice(0, 170)}`);
}
try {
  await readPage('https://www.toyosu-market.or.jp/');
  const links = await pg.evaluate((src) => { const re = new RegExp(src); const seen = new Set(); const out = []; for (const a of document.querySelectorAll('a[href]')) { const t = (a.innerText || '').trim(); if (t && re.test(t) && !seen.has(a.href)) { seen.add(a.href); out.push([t.slice(0, 60), a.href]); } } return out.slice(0, 5); }, KEY.source);
  console.log(`- たどるリンク ${links.length} 本`);
  for (const [t, u] of links) {
    if (Date.now() - t0 > 200000) { console.log('- 時間切れ'); break; }
    console.log(`### ${t}`);
    try { await readPage(u); } catch (e) { console.log(`- 失敗 ${String(e).slice(0, 120)}`); }
  }
} catch (e) { console.log(`- 失敗 ${String(e).slice(0, 160)}`); }
await pg.close().catch(() => {});
await b.close().catch(() => {});
JSEOF
VER="$(curl -sS --max-time 5 "http://127.0.0.1:${CDP_PORT:-18810}/json/version" 2>/dev/null | head -c 100)"
if [ -z "$VER" ]; then echo "- ⚠️ Chrome が CDP で応答しない。ここで止める（起動はしない）" >> "$OUT"; cat "$OUT"; exit 0; fi
"$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo >> "$OUT"; echo "**読むだけ。LLM 不使用（\$0／回）。** ログインしていない公開ページの文字だけ。" >> "$OUT"
cat "$OUT"
exit 0
