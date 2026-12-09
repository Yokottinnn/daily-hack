#!/bin/bash
# **ふるさと納税おせち記事（furusato-osechi-shimekiri-2026）のリンク先 12 本が開けるかを確かめる（t1831・読むだけ・買わない）。** 返礼品 10 品のページと、楽天の年末の案内 2 ページを開き、HTTP・題名・「寄付する」系の文言・締め切りの語を出す。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1831"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-furusato-links-1210.md"
mkdir -p "$RDIR"
{ echo "# ふるさと納税おせちのリンク先の確認（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.furusato-links-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const URLS = [
  'https://item.rakuten.co.jp/f403440-sue/115-1259-08/',
  'https://item.rakuten.co.jp/f272132-izumisano/y015/',
  'https://item.rakuten.co.jp/f232190-komaki/a37_001/',
  'https://item.rakuten.co.jp/f261009-kyoto/a-aam003/',
  'https://item.rakuten.co.jp/f261009-kyoto/a-pf001/',
  'https://item.rakuten.co.jp/f261009-kyoto/a-qn1002/',
  'https://item.rakuten.co.jp/f261009-kyoto/a-zv001/',
  'https://item.rakuten.co.jp/f261009-kyoto/b2095-r/',
  'https://item.rakuten.co.jp/f262064-kameoka/85162-30039062/',
  'https://item.rakuten.co.jp/f402061-tagawashi/ht103-0017/',
  'https://event.rakuten.co.jp/furusato/special/yearend/',
  'https://event.rakuten.co.jp/furusato/special/yearend-delivery/',
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
const t0 = Date.now();
let ok = 0;
for (const u of URLS) {
  if (Date.now() - t0 > 240000) { console.log(`- ⏱ 時間切れ（${u} 以降は読めていない）`); break; }
  try {
    const r = await pg.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '');
      const hit = (re) => (t.match(re) || [])[0] || '—';
      return { title: document.title, len: t.length, cart: /寄付する|買い物かごに入れる|カートに入れる/.test(t), soldout: /売り切れ|在庫なし|受付を終了|受付終了|販売期間外/.test(t) ? hit(/売り切れ|在庫なし|受付を終了|受付終了|販売期間外/) : '無し', deadline: hit(/[^\n]{0,30}(申込|受付|締切|締め切り)[^\n]{0,40}/), price: hit(/[0-9,]{4,9}\s*円/) };
    });
    console.log(`- HTTP ${r ? r.status() : '?'}｜${u}\n  題名: ${info.title.slice(0, 80)}｜本文 ${info.len} 字｜寄付/かご ${info.cart}｜売り切れ・終了の語: ${info.soldout}｜金額の先頭: ${info.price}｜締切の語: ${String(info.deadline).replace(/\s+/g, ' ').slice(0, 90)}`);
    ok++;
  } catch (e) { console.log(`- ⚠️ ${u}: ${String(e).slice(0, 120)}`); }
}
console.log(`\n対象 ${URLS.length} / 開けた ${ok}`);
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
