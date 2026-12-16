#!/bin/bash
# **FP 無料相談 4 社の公式サイトの URL を、検索結果から探す（t1891・読むだけ・$0）。** 公式の URL を推測で打たないため。
# 費用: 1 回 $0・1 日 $0・1 か月 $0（1 回きり・AI 不使用）
set -uo pipefail
TID="t1891"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-fp-official-urls.md"
mkdir -p "$RDIR"
{ echo "# FP 無料相談 4 社の公式 URL（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-fp-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const QUERIES = ['ガーデン FP 無料相談 公式', 'FPカフェ 無料相談 公式サイト', 'ファイナンシャルプランナーに相談 無料 公式', '保険ランドリー 無料相談 公式'];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
for (const q of QUERIES) {
  console.log(`\n## 検索｜${q}`);
  try {
    await pg.goto('https://www.google.com/search?hl=ja&q=' + encodeURIComponent(q), { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(2500);
    const rs = await pg.evaluate(() => [...document.querySelectorAll('a h3')].slice(0, 10).map((h) => { const a = h.closest('a'); return { t: h.textContent.trim(), u: a ? a.href : '' }; }));
    for (const r of rs) console.log(`- ${r.t} → ${r.u}`);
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
run_limited 200 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
