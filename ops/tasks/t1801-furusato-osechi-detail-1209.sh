#!/bin/bash
# **楽天ふるさと納税のおせち 10 品の寄付額・申込の締め切り・お届け日を、行ごとに全部読む。主画像も保存（t1801・読むだけ・申込まない）。** t1800 は行が短く切れて締め切りが読めなかった。記事 furusato-osechi-shimekiri-2026 の材料。
# 公開ページの文字と画像だけを読む。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1801"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-furusato-osechi-detail-1209.md"
DIR="$RDIR/furusato-osechi-assets"
mkdir -p "$RDIR" "$DIR"
{ echo "# 楽天ふるさと納税 おせち 10 品の詳細（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.furusato-osechi-detail-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const DIR = process.env.GRAB_DIR;
const ITEMS = [
  ['tagawa-hakata', 'https://item.rakuten.co.jp/f402061-tagawashi/ht103-0017/'],
  ['izumisano-itamae', 'https://item.rakuten.co.jp/f272132-izumisano/y015/'],
  ['komaki-senga', 'https://item.rakuten.co.jp/f232190-komaki/a37_001/'],
  ['kameoka-nomura', 'https://item.rakuten.co.jp/f262064-kameoka/85162-30039062/'],
  ['kyoto-iwamoto', 'https://item.rakuten.co.jp/f261009-kyoto/a-zv001/'],
  ['kyoto-yasaka', 'https://item.rakuten.co.jp/f261009-kyoto/b2095-r/'],
  ['kyoto-fukujuan', 'https://item.rakuten.co.jp/f261009-kyoto/a-aam003/'],
  ['sue-hakataiwai', 'https://item.rakuten.co.jp/f403440-sue/115-1259-08/'],
  ['kyoto-douraku', 'https://item.rakuten.co.jp/f261009-kyoto/a-pf001/'],
  ['kyoto-yumenomai', 'https://item.rakuten.co.jp/f261009-kyoto/a-qn1002/'],
];
const RE = /(寄付金額|寄附金額|寄付額|受付|締切|締め切り|期日|期限|入金|決済|までに|お届け|配達|発送|配送|年内|12月|北海道|沖縄|離島|容量|内容量|人前|品|段|冷凍|冷蔵|消費期限|賞味期限|変更|キャンセル)/;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
const t0 = Date.now();
for (const [key, u] of ITEMS) {
  if (Date.now() - t0 > 240000) { console.log('時間切れ ' + key); continue; }
  console.log(`\n## ${key}｜${u}`);
  try {
    const r = await pg.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => {
      const og = (document.querySelector('meta[property="og:image"]') || {}).content || '';
      const ld = [...document.querySelectorAll('script[type="application/ld+json"]')].map((s) => s.textContent).join(' ');
      const m = ld.match(/"price"\s*:\s*"?(\d+)/);
      const mainImg = [...document.querySelectorAll('img')].filter((i) => i.naturalWidth >= 300).slice(0, 3).map((i) => i.currentSrc || i.src);
      return { title: document.title, text: (document.body.innerText || '').replace(/\n{3,}/g, '\n\n'), og, price: m ? m[1] : '', mainImg };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜題名: ${info.title.slice(0, 160)}｜JSON-LD 価格: ${info.price || '—'}`);
    const lines = info.text.split('\n').map((x) => x.trim()).filter(Boolean);
    const seen = new Set();
    const out = [];
    lines.forEach((ln, idx) => {
      if (RE.test(ln) && ln.length <= 600 && !seen.has(ln)) { seen.add(ln); out.push(`[${idx}] ${ln}`); }
    });
    console.log('関係する行:\n```\n' + out.slice(0, 90).join('\n') + '\n```');
    const imgUrl = info.og || info.mainImg[0] || '';
    console.log(`主画像: ${imgUrl}｜候補: ${info.mainImg.join(' , ')}`);
    if (imgUrl) {
      try {
        const ir = await ctx.request.get(imgUrl, { headers: { Referer: u }, timeout: 20000 });
        const buf = await ir.body();
        const ext = (imgUrl.split('?')[0].match(/\.(png|jpg|jpeg|gif|webp)$/i) || [, 'jpg'])[1];
        fs.writeFileSync(path.join(DIR, `${key}.${ext}`), buf);
        console.log(`- 保存 ${key}.${ext}｜HTTP ${ir.status()}｜${buf.length} bytes`);
      } catch (e) { console.log('- 画像保存エラー ' + String(e).slice(0, 120)); }
    }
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
GRAB_DIR="$DIR" run_limited 280 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
