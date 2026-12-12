#!/bin/bash
# **引越し会社・サービスのロゴを公式から取る（t1894・読むだけ）。** 画像を base64 でレポートに出す。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1894"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-hikkoshi-logos-1212.md"
mkdir -p "$RDIR"
{ echo "# 引越しロゴ（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-logo-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const L = [
  ['nx', 'https://www.nipponexpress.com/jp/ja/site/hikkoshi/img/cmn/logo_hikkoshi.png'],
  ['yamato-art', 'https://www.008008.jp/common/img/header/logo.png'],
  ['yamato-watashi', 'https://www.008008.jp/moving/single/images/index/intro-logo.png'],
  ['hakobu', 'https://hikkoshizamurai.jp/pg_img/73x41/hakobuyo_logo.gif'],
  ['samurai-wh', 'https://hikkoshizamurai.jp/dst/pc/img/header_logo_wh.svg'],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
for (const [k, u] of L) {
  try {
    const r = await ctx.request.get(u, { timeout: 20000 });
    const buf = await r.body();
    console.log(`\n## ${k}｜${u}｜HTTP ${r.status()}｜${buf.length} bytes｜${r.headers()['content-type']}`);
    console.log('```b64\n' + buf.toString('base64') + '\n```');
  } catch (e) { console.log(`\n## ${k}｜エラー ${String(e).slice(0, 150)}`); }
}
process.exit(0);
JSEOF
"$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
head -c 3000 "$OUT"
