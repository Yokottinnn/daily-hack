#!/bin/bash
# **年賀状 3 社の公式ロゴと公式画像を取る（t1772・取るだけ・買わない）。** 2026-12-07 blog3: 比較記事 nenga-insatsu-ima-ma-ni-au-2027 の
# ロゴ（名前の左）とアイキャッチの素材。挨拶状ドットコムは海外からのアクセスを制限していてクラウドから取れない（403・日本国内のみ）ので、Mac で取る。
# 公開ページ・公開画像だけを開く（ログインが要るページは開かない）。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1772"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-nenga-assets-1207.md"
DIR="$RDIR/nenga-assets"
mkdir -p "$RDIR" "$DIR"
{ echo "# 年賀状 3 社のロゴと公式画像（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.grab-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const DIR = process.env.GRAB_DIR;
// [保存名, URL, 参照元]
const FILES = [
  ['aisatsujo-logo_nenga.svg', 'https://nenga.aisatsujo.jp/group_common/images/group_logo/logo_nenga.svg', 'https://nenga.aisatsujo.jp/'],
  ['aisatsujo-ogp.jpg', 'https://nenga.aisatsujo.jp/images/ogp.jpg', 'https://nenga.aisatsujo.jp/'],
  ['netsquare-og_image.jpg', 'https://cdnenga.print-netsquare.com/img/og_image.jpg', 'https://nenga.print-netsquare.com/'],
  ['rakpo-hlogo.png', 'https://rakpo.com/images/hlogo.png', 'https://rakpo.com/'],
  ['rakpo-ogp.png', 'https://rakpo.com/images/ogp.png', 'https://rakpo.com/'],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const t0 = Date.now();
for (const [name, url, ref] of FILES) {
  if (Date.now() - t0 > 150000) { console.log('時間切れ ' + name); continue; }
  try {
    const r = await ctx.request.get(url, { headers: { Referer: ref }, timeout: 20000 });
    const buf = await r.body();
    fs.writeFileSync(path.join(DIR, name), buf);
    console.log(`- ${name}｜HTTP ${r.status()}｜${buf.length} bytes｜${r.headers()['content-type'] || '?'}｜${url}`);
  } catch (e) { console.log(`- ${name}｜エラー ${String(e).slice(0, 160)}`); }
}
// 年賀状スクエアのロゴ: ヘッダーの img / svg / 背景画像を洗う（候補だけ。選ぶのはクラウド側で目で見て）
const pg = await ctx.newPage();
await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
try {
  await pg.goto('https://nenga.print-netsquare.com/', { waitUntil: 'domcontentloaded', timeout: 30000 });
  await pg.waitForTimeout(3000);
  const info = await pg.evaluate(() => {
    const abs = (u) => { try { return new URL(u, location.href).href; } catch { return u; } };
    const imgs = [...document.querySelectorAll('header img, .header img, #header img, h1 img, a[href="/"] img, img[alt*="スクエア"], img[src*="logo"]')]
      .map((i) => `${abs(i.currentSrc || i.src)}｜alt=${i.alt}｜${i.naturalWidth}x${i.naturalHeight}`);
    const bgs = [...document.querySelectorAll('header *, h1, h1 *, .logo, [class*="logo"]')]
      .map((e) => getComputedStyle(e).backgroundImage).filter((v) => v && v !== 'none').slice(0, 10);
    const icons = [...document.querySelectorAll('link[rel*="icon"]')].map((l) => abs(l.href));
    return { imgs: [...new Set(imgs)].slice(0, 12), bgs: [...new Set(bgs)], icons };
  });
  console.log('\n## 年賀状スクエアのロゴ候補\n' + info.imgs.map((x) => '- img: ' + x).join('\n') + '\n' + info.bgs.map((x) => '- bg: ' + x).join('\n') + '\n' + info.icons.map((x) => '- icon: ' + x).join('\n'));
  // 見つかった img / bg のうち「logo」「年賀状スクエア」を含むものを保存する
  const urls = new Set();
  for (const s of info.imgs) { const u = s.split('｜')[0]; if (/logo|header|スクエア|sq/i.test(s)) urls.add(u); }
  for (const s of info.bgs) { const m = s.match(/url\("?([^")]+)"?\)/); if (m) urls.add(m[1]); }
  let n = 0;
  for (const u of urls) {
    if (n >= 6) break;
    try {
      const r = await ctx.request.get(u, { headers: { Referer: 'https://nenga.print-netsquare.com/' }, timeout: 15000 });
      const buf = await r.body();
      const ext = (u.split('?')[0].match(/\.(svg|png|jpg|jpeg|gif|webp)$/i) || [, 'bin'])[1];
      const name = `netsquare-cand${++n}.${ext}`;
      fs.writeFileSync(path.join(DIR, name), buf);
      console.log(`- ${name}｜HTTP ${r.status()}｜${buf.length} bytes｜${u}`);
    } catch (e) { console.log('- 保存エラー ' + u + ' ' + String(e).slice(0, 100)); }
  }
} catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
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
GRAB_DIR="$DIR" run_limited 240 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
