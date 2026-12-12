#!/bin/bash
# **日通 単身パックLの割増・割引・料金表（t1893・読むだけ）。** 折りたたみ内の文字（textContent）と料金表へのリンク・PDF を読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1893"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-nx-tanshin-surcharge-1212.md"
mkdir -p "$RDIR"
{ echo "# 日通 単身パックの割増（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-nx-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const URLS = [
  'https://www.nipponexpress.com/jp/ja/site/hikkoshi/moving-s/tanshinpack-s-l/',
  'https://www.nipponexpress.com/jp/ja/site/hikkoshi/moving-s/tanshinpack-t/',
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
for (const url of URLS) {
  console.log(`\n## ${url}`);
  const pg = await ctx.newPage();
  try {
    await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await pg.waitForTimeout(3000);
    const info = await pg.evaluate(() => {
      const all = (document.body.textContent || '').replace(/\s+/g, ' ');
      const out = [];
      for (const m of all.matchAll(/(割増料金|割引料金|繁忙期|基本料金|料金表)/g)) { out.push(all.slice(Math.max(0, m.index - 80), m.index + 420)); if (out.length > 14) break; }
      const ls = [...document.querySelectorAll('a[href]')].map((a) => a.href + '｜' + (a.textContent || '').trim().replace(/\s+/g, ' ').slice(0, 30)).filter((x) => /pdf|price|料金|割増|割引|campaign/i.test(x));
      const tbl = [...document.querySelectorAll('table')].map((t) => (t.innerText || t.textContent || '').replace(/\s+/g, ' ').slice(0, 1500));
      return { out, ls: [...new Set(ls)].slice(0, 30), tbl };
    });
    console.log('周辺の文:\n' + info.out.map((x) => '- ' + x).join('\n'));
    console.log('リンク:\n' + info.ls.map((x) => '- ' + x).join('\n'));
    console.log('表:\n' + info.tbl.map((x) => '- ' + x).join('\n'));
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
  await pg.close().catch(() => {});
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
run_limited 200 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
