#!/bin/bash
# x781（2026-12-28・読むだけ・$0）: x780 で拾った伸びている投稿 14 本を、投稿のページを開いて本文・日付・いいね数・画像を読む（syndication が空だったため）。何も押さない。他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x781-read-buzz-status-pages.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 伸びている投稿の本文（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x781.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const IDS = ['2132672006176866697','2135046218237751743','2137020655123988563','2134855582201069773','2135586199087493493','2136024115371016598','2133837286328672702','2136781158465827212','2136818814818058568','2135683680966459431','2137337870671310976','2133457170788159598','2137419936368885969','2134982689988255782'];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const mask = s => String(s || '').replace(/@[A-Za-z0-9_]{2,15}/g, '@<伏せ>');
for (const id of IDS) {
  const p = await b.contexts()[0].newPage();
  console.log('\n### ' + id);
  try {
    await p.goto('https://x.com/i/status/' + id, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForSelector('article', { timeout: 12000 });
    await p.waitForTimeout(1500);
    const r = await p.evaluate(() => {
      const a = document.querySelector('article');
      const t = (a.querySelector('[data-testid="tweetText"]') || {}).innerText || '';
      const time = (a.querySelector('time') || {}).dateTime || '';
      const g = n => ((a.querySelector(`[data-testid="${n}"]`) || {}).innerText || '').replace(/\s+/g, ' ');
      const imgs = [...a.querySelectorAll('[data-testid="tweetPhoto"] img')].length;
      return { t, time, like: g('like') || g('unlike'), rt: g('retweet'), rep: g('reply'), imgs };
    });
    console.log(`- 日付 ${r.time.slice(0, 10)} ／ いいね ${r.like} ／ RT ${r.rt} ／ 返信 ${r.rep} ／ 画像 ${r.imgs} 枚`);
    console.log('```text\n' + mask(r.t).slice(0, 600) + '\n```');
  } catch (e) { console.log('- 失敗: ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
