#!/bin/bash
# x596（2026-12-05・読むだけ・LLM 不使用・$0）: 次の候補（ポイ活）の下調べ。12 月の楽天スーパーSALE の 2026 年の日程と上限を、楽天市場の公式ページで読む（11/20 時点で未発表だった・記事 rakuten-blackfriday-vs-supersale-dec-2026）。何も押さない。ログインが要るページは開かない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x596-read-rakuten-supersale-official.md"; PORT="${CDP_PORT:-18810}"; W="$HOME/.openclaw/workspace"; mkdir -p "$RDIR"
{ echo "# 楽天スーパーSALE（公式）を読む（x596・\$0）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -n "$PWDIR" ] || { echo "⚠️ playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
VER="$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 100)"
[ -n "$VER" ] || { echo "⚠️ Chrome が CDP で応答しない。起動はしない。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
run_limited() { local lim="$1"; shift; "$@" & local pid=$! t0; t0=$(date +%s); while kill -0 "$pid" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }; sleep 2; done; wait "$pid" 2>/dev/null; }
SCRIPT="$RDIR/.x596-render.js"
cat > "$SCRIPT" <<'JS'
const { chromium } = require(process.env.PW_DIR + '/playwright-core');
const PAGES = [
  ['楽天スーパーSALE（公式）', 'https://event.rakuten.co.jp/supersale/'],
  ['楽天市場のキャンペーン一覧（公式）', 'https://event.rakuten.co.jp/'],
];
(async () => {
  const b = await chromium.connectOverCDP('http://127.0.0.1:' + process.env.CDP_PORT);
  const ctx = b.contexts()[0] || (await b.newContext());
  for (const [name, url] of PAGES) {
    const p = await ctx.newPage();
    console.log('## ' + name + '\n- ' + url + '\n');
    try {
      await p.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(6000);
      const r = await p.evaluate(() => {
        const t = (document.body && document.body.innerText) || '';
        const lines = t.split('\n').map(s => s.trim()).filter(Boolean);
        const hit = lines.filter(s => /(12月|11月|1月)\s*\d{1,2}日|\d{1,2}\/\d{1,2}|スーパーSALE|買いまわり|買い回り|ポイント上限|最大\d+倍|開催/.test(s) && s.length <= 90);
        return { title: document.title, len: t.length, hit: hit.slice(0, 70) };
      });
      console.log('- タイトル: ' + r.title + ' ／ 本文の長さ ' + r.len + '\n\n```text\n' + r.hit.join('\n') + '\n```\n');
    } catch (e) { console.log('⚠️ ' + String(e).slice(0, 150) + '\n'); } finally { await p.close(); }
  }
  await b.close().catch(() => {});
})();
JS
RES="$RDIR/.x596-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" run_limited 150 node "$SCRIPT" > "$RES" 2>&1; RC=$?
echo "終了コード **$RC**" >> "$OUT"; echo >> "$OUT"
if [ -s "$RES" ]; then cat "$RES" >> "$OUT"; else echo "⚠️ 出力が空（$RC）" >> "$OUT"; fi
rm -f "$SCRIPT" "$RES"; echo >> "$OUT"; echo "LLM 不使用。**\$0/回**。" >> "$OUT"; head -c 300 "$OUT"; exit 0
