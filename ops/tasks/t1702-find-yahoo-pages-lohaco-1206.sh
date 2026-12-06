#!/bin/bash
# **LOHACO の 5 件に対応する Yahoo!ショッピング本体（store.shopping.yahoo.co.jp）の商品ページを探す（t1702・読むだけ・買わない）。**
# 2026-12-06 blog3: LOHACO はバリューコマースの提携が無く成果リンクにならない。型番で検索し、題名に型番が入る商品の URL・題名・価格を出す。
# ログインが要るページの本文は保存しない（検索結果の題名・価格・URL だけ）。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1702"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-find-yahoo-pages.md"
mkdir -p "$RDIR"
{ echo "# Yahoo! 本体の商品ページ探し（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-yahoo-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const Q = [
  ['ymm-w402', '山善 ミニホットマット YMM-W402', ['YMM-W402']],
  ['eb50rb-8', 'オーラルB マルチアクションブラシ EB50RB-8', ['EB50RB-8', 'EB50RB8']],
  ['dsf-ve122', '山善 DSF-VE122', ['DSF-VE122']],
  ['dsf-s123', '山善 DSF-S123', ['DSF-S123']],
  ['dmsf-j063', '山善 DMSF-J063', ['DMSF-J063']],
];
const norm = (s) => String(s || '').normalize('NFKC').toUpperCase().replace(/[\s\-‐－]/g, '');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
for (const [id, kw, must] of Q) {
  console.log(`\n## ${id}（検索語: ${kw}）`);
  if (Date.now() - t0 > 230000) { console.log('時間切れ'); continue; }
  try {
    await pg.goto(`https://shopping.yahoo.co.jp/search?p=${encodeURIComponent(kw)}`, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await pg.waitForTimeout(4000);
    const rows = await pg.evaluate(() => {
      const out = [];
      for (const e of document.querySelectorAll('[class*="SearchResult_SearchResultItem"]')) {
        if (e.parentElement && e.parentElement.closest('[class*="SearchResult_SearchResultItem"]')) continue;
        const links = [...e.querySelectorAll('a[href]')];
        const a = links.find((x) => /store\.shopping\.yahoo\.co\.jp\/[^/]+\/[^/?#]+\.html/.test(x.href)) || links.find((x) => /shopping\.yahoo\.co\.jp/.test(x.href));
        if (!a) continue;
        const txt = (e.innerText || '').replace(/\s+/g, ' ');
        out.push({ url: a.href.split('?')[0], title: (a.getAttribute('title') || a.innerText || txt).trim().slice(0, 120), all: txt.slice(0, 400), price: (txt.match(/([0-9,]{3,})\s*円/) || [])[1] || '', pr: /PR|広告/.test(txt.slice(0, 20)) });
      }
      return out;
    });
    console.log(`結果 ${rows.length} 件`);
    let hit = 0;
    for (const r of rows.slice(0, 30)) {
      const ok = must.some((m) => norm(r.all).includes(norm(m)));
      if (!ok) continue;
      hit++; if (hit > 6) break;
      console.log(`- 型番一致 | ${r.url} | ${r.title} | ${r.price}円 | PR=${r.pr}`);
    }
    if (!hit) console.log('- 型番一致なし（上位 3 件: ' + rows.slice(0, 3).map((r) => r.title.slice(0, 50)).join(' / ') + '）');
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
