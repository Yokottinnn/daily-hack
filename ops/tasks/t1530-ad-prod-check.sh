#!/bin/bash
# **本番で AdSense の自動広告がどこに入り、どれが隠れたかを読む（t1530）。** 読むだけ・LLM 不使用・$0／回。
# 2026-12-05 利用者「見出しの真下・カードの列の中・段落のあいだに広告を入れないで」→ PR #2125 で隠す仕組みを入れた。
# 本番のページを Mac の Chrome で開き、広告が入るまで待って、広告ごとに「前後の要素・親・隠れたか・高さ」を記録する。画面は保存しない。
# ページは公開のものだけ（ログインが要るページは開かない）。広告は 1 ページ 1 回開くだけ（自分で押さない・再読み込みしない）。

set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1530-ad-prod-check.md"
PORT="${CDP_PORT:-18810}"
mkdir -p "$RDIR"
{
  echo "# 本番の AdSense 自動広告の入り方（t1530・**\$0**）"
  echo ""
  echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"
  echo ""
} > "$OUT"

PWDIR=""
for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do
  if [ -d "$d/playwright-core" ]; then PWDIR="$d"; break; fi
done
if [ -z "$PWDIR" ]; then
  { echo "⚠️ \`playwright-core\` が無い。ここで止める。"; } >> "$OUT"; cat "$OUT"; exit 0
fi
VER="$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 200)"
if [ -z "$VER" ]; then
  { echo "- ⚠️ Chrome が CDP（$PORT）で応答しない。新しく起動はしない。ここで止める。"; } >> "$OUT"; cat "$OUT"; exit 0
fi
echo "- \`playwright-core\`: **\`$PWDIR\`**／Chrome: **CDP $PORT で応答あり**" >> "$OUT"
echo "" >> "$OUT"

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

SCRIPT="$RDIR/.t1530-ad.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const PAGES = [
  '/', '/category/wangan-life/', '/category/rankings/', '/category/campaigns/',
  '/posts/chuo-nenmatsu-gomi-tsukishima-2026/', '/posts/dream-tennis-ariake-2026/', '/posts/air-fryer-comparison-2026/',
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const t0 = Date.now();
for (const path of PAGES) {
  if (Date.now() - t0 > 175000) { console.log(`- ⏱ 時間切れ（${path} 以降は次の回）`); break; }
  const p = await ctx.newPage();
  await p.setViewportSize({ width: 1280, height: 900 });
  try {
    await p.goto('https://daily-hack.fieldbeside.com' + path, { waitUntil: 'load', timeout: 25000 });
    await p.waitForTimeout(6000);
    // 広告は遅れて入るので、ゆっくり下まで流して待つ（押さない・再読み込みしない）
    const h = await p.evaluate(() => document.documentElement.scrollHeight);
    for (let y = 0; y < Math.min(h, 9000); y += 700) { await p.evaluate((yy) => window.scrollTo(0, yy), y); await p.waitForTimeout(500); }
    await p.waitForTimeout(3000);
    const r = await p.evaluate(() => {
      const d = (e) => e ? e.tagName.toLowerCase() + (typeof e.className === 'string' && e.className.trim() ? '.' + e.className.trim().split(/\s+/).slice(0, 2).join('.') : '') : 'なし';
      const hasHideCss = [...document.styleSheets].some((s) => { try { return [...s.cssRules].some((r) => (r.cssText || '').includes('data-ad-hide')); } catch { return false; } });
      const ads = [...document.querySelectorAll('.google-auto-placed')].map((el) => {
        const par = el.parentElement; const cs = getComputedStyle(el); const rc = el.getBoundingClientRect();
        return { hide: el.hasAttribute('data-ad-hide'), disp: cs.display, h: Math.round(rc.height), prev: d(el.previousElementSibling), next: d(el.nextElementSibling), par: d(par) + '(' + getComputedStyle(par).display + ')' };
      });
      return { ads, hasHideCss, anchor: !!document.querySelector('ins.adsbygoogle[data-anchor-status], .google-anchor, [id^="aswift"]') };
    });
    console.log(`\n## ${path}\n- 隠す CSS が読み込まれている: ${r.hasHideCss ? 'はい' : '**いいえ**'}／自動広告の入れ物: **${r.ads.length}** 個`);
    for (const a of r.ads) console.log(`- ${a.hide ? '🙈隠した' : (a.disp === 'none' ? '🙈隠れた(CSS)' : '👁見える')} 高さ${a.h}px｜前=${a.prev}｜次=${a.next}｜親=${a.par}`);
  } catch (e) { console.log(`\n## ${path}\n- ⚠️ 失敗: ${String(e).slice(0, 120)}`); }
  await p.close().catch(() => {});
}
process.exit(0);
JS
RES="$RDIR/.t1530-res.txt"
PW_DIR="$PWDIR" CDP_PORT="$PORT" run_limited 200 node "$SCRIPT" > "$RES" 2>&1
echo "rc=$?" >> "$OUT"
cat "$RES" >> "$OUT"
head -c 9000 "$OUT"
