#!/bin/bash
# x613（2026-12-06）: DAIBAKUSHOW 2026 の公式サイトに、出演者（コンビ）の写真があるかを読む。読むだけ・$0・LLM 不使用。
# レビューのコメント「実際のコンビの画像を取得してきて」に応えるための下調べ。画像は保存しない。URL・alt・大きさ・出所の文だけを出す。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x613-read-daibakushow-official.md"; PORT="${CDP_PORT:-18810}"
mkdir -p "$RDIR"
PWDIR=""; for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
{ echo "# 公式サイトの出演者の写真（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"; echo; } > "$OUT"
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
SCRIPT="$RDIR/.x613.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
const urls = ['https://daibakushow.yoshimoto.co.jp/', 'https://daibakushow.yoshimoto.co.jp/lineup/', 'https://daibakushow.yoshimoto.co.jp/cast/', 'https://daibakushow.yoshimoto.co.jp/artist/'];
for (const u of urls) {
  console.log(`## ${u}`);
  try {
    const r = await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(3500);
    console.log(`- 状態 ${r ? r.status() : '?'} ／ 題名 ${await p.title()} ／ 最終 URL ${p.url()}`);
    for (let i = 0; i < 6; i++) { await p.evaluate(() => window.scrollBy(0, 1800)); await p.waitForTimeout(500); }
    const info = await p.evaluate(() => {
      const imgs = [...document.querySelectorAll('img')].map(i => ({ src: i.currentSrc || i.src, alt: (i.alt || '').slice(0, 40), w: i.naturalWidth, h: i.naturalHeight })).filter(i => i.src && i.w >= 200);
      const links = [...new Set([...document.querySelectorAll('a[href]')].map(a => a.href).filter(h => /daibakushow/.test(h)))].slice(0, 40);
      const foot = [...document.querySelectorAll('footer, .copyright, small')].map(e => e.textContent.trim().replace(/\s+/g, ' ').slice(0, 160)).filter(Boolean).slice(0, 4);
      return { imgs: imgs.slice(0, 80), n: imgs.length, links, foot };
    });
    console.log(`- 大きい画像 ${info.n} 枚（先頭 80 件を出す）`);
    info.imgs.forEach(i => console.log(`  - ${i.w}x${i.h} alt「${i.alt}」 ${i.src.slice(0, 150)}`));
    console.log(`- 同サイト内のリンク（先頭 40）\n${info.links.map(l => '  - ' + l).join('\n')}`);
    console.log(`- 権利の表記: ${info.foot.join(' | ')}`);
  } catch (e) { console.log(`- ⚠️ ${String(e).slice(0, 140)}`); }
  console.log('');
}
await p.close().catch(() => {}); await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$SCRIPT" > "$RDIR/.x613-res.md" 2>&1 &
PID=$!; t0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "⚠️ 200 秒で打ち切り" >> "$OUT"; break; }; sleep 3; done
[ -s "$RDIR/.x613-res.md" ] && cat "$RDIR/.x613-res.md" >> "$OUT" || echo "⚠️ 出力が空" >> "$OUT"
rm -f "$SCRIPT" "$RDIR/.x613-res.md"
cat "$OUT" | head -c 400; exit 0
