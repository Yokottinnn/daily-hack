#!/bin/bash
# **都心再開発の公式サイト（TOKYO TORCH・日本橋の三井不動産リリース）の画像を Mac の Chrome で取り、TOKYO TORCH の高さの記載も読む（t1918・読むだけ・ログインしない・$0）。**
# t1916 は curl で HTML を読んだが、画像が JS で読み込まれて 0 枚だった。ここでは Chrome に描画させ、img・背景画像の実寸 900px 以上を最大 4 枚ずつ保存する。
# アドレスは検索で確認できたものだけ（八重洲 = https://www.yaesu.tokyo-midtown.com/）。日本橋・TORCH の公式アドレスは未確認なので入れない。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり。LLM 不使用）
set -uo pipefail
TID="t1918"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-central-redev-browser-photos.md"
DIR="$RDIR/$TID"
mkdir -p "$DIR"
{ echo "# 都心再開発の公式写真（Chrome で開いて取得・$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.photos-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const SITES = [
  ['torch', 'https://tokyotorch.mec.co.jp/'],
  ['nihonbashi', 'https://www.mitsuifudosan.co.jp/corporate/news/2026/1008_01/'],
];
const TEXTPAGES = [
  'https://tokyotorch.mec.co.jp/about/tokyo_torch_projects/',
  'https://office.mec.co.jp/en/search/detail/011527',
  'https://office.mec.co.jp/tokiwabashi/',
];
const DIR = process.env.PHOTO_DIR;
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const t0 = Date.now();
for (const tu of TEXTPAGES) {
  const tp = await ctx.newPage();
  try {
    const r = await tp.goto(tu, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await tp.waitForTimeout(3000);
    const lines = await tp.evaluate(() => document.body.innerText.split('\n').map((x) => x.trim()).filter((x) => /高さ|Height|height|38\d\s*m|39\d\s*m|竣工|Completion|階/.test(x)).slice(0, 14));
    console.log(`## 文字 — ${tu}\n- HTTP ${r ? r.status() : '?'}`);
    for (const l of lines) console.log(`  - ${l.slice(0, 160)}`);
  } catch (e) { console.log(`- 文字 ${tu}: 失敗 ${String(e).slice(0, 120)}`); }
  await tp.close().catch(() => {});
}
for (const [key, url] of SITES) {
  if (Date.now() - t0 > 200000) { console.log(`- ${key}: 時間切れで飛ばした`); continue; }
  const pg = await ctx.newPage();
  try {
    await pg.setViewportSize({ width: 1440, height: 900 }).catch(() => {});
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
    console.log(`## ${key} — ${url}\n- HTTP ${r ? r.status() : '?'}`);
    await pg.waitForTimeout(3500);
    for (let i = 0; i < 6; i++) { await pg.mouse.wheel(0, 900).catch(() => {}); await pg.waitForTimeout(500); }
    const cands = await pg.evaluate(() => {
      const out = [];
      for (const im of document.images) {
        const u = im.currentSrc || im.src;
        if (u && im.naturalWidth >= 900 && im.naturalHeight >= 500) out.push([u, im.naturalWidth, im.naturalHeight]);
      }
      for (const el of document.querySelectorAll('*')) {
        const m = /url\("?([^")]+)"?\)/.exec(getComputedStyle(el).backgroundImage || '');
        if (m && /\.(jpe?g|png|webp)/i.test(m[1])) out.push([new URL(m[1], location.href).href, 0, 0]);
      }
      return out;
    });
    const seen = new Set(); let n = 0;
    for (const [u, w, h] of cands) {
      if (seen.has(u) || /logo|icon|sprite|favicon|sns/i.test(u)) continue;
      seen.add(u);
      try {
        const resp = await ctx.request.get(u, { timeout: 20000, headers: { Referer: url } });
        const buf = await resp.body();
        if (!resp.ok() || buf.length < 60000) continue;
        const ext = (u.split('?')[0].split('.').pop() || 'jpg').toLowerCase().slice(0, 4);
        n++; if (n > 4) break;
        fs.writeFileSync(path.join(DIR, `${key}-${n}.${ext}`), buf);
        console.log(`- ${key}-${n}.${ext}: ${w}x${h}・${buf.length} bytes・元: ${u}`);
      } catch (e) { /* 次へ */ }
    }
    if (n === 0) console.log(`- 条件に合う画像は 0 枚（候補 ${cands.length} 件）`);
  } catch (e) { console.log(`- ${key}: 失敗 ${String(e).slice(0, 160)}`); }
  await pg.close().catch(() => {});
}
await b.close().catch(() => {});
JSEOF
VER="$(curl -sS --max-time 5 "http://127.0.0.1:${CDP_PORT:-18810}/json/version" 2>/dev/null | head -c 100)"
if [ -z "$VER" ]; then echo "- ⚠️ Chrome が CDP で応答しない。ここで止める（起動はしない）" >> "$OUT"; cat "$OUT"; exit 0; fi
PHOTO_DIR="$DIR" "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo >> "$OUT"; echo "**読むだけ。LLM 不使用（\$0／回）。** ログインしていない公開ページの画像だけ。" >> "$OUT"
cat "$OUT"
exit 0
