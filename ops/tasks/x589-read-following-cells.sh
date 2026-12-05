#!/bin/bash
# x589（2026-12-05・読むだけ・LLM 不使用・$0）: x588 で「フォロー中ボタンがある欄だけ拾う」にしたが、following は 684→689 で変わらなかった。
# 一覧の各ユーザー欄のボタンが実際にどうなっているかを読む（ボタンの種類ごとの数・フォローしていないと覚えている人の欄のボタン）。あわせてプロフィールのヘッダーの実数（フォロー中／フォロワー）を読む。何も押さない。ハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x589-read-following-cells.md"; PORT="${CDP_PORT:-18810}"; W="$HOME/.openclaw/workspace"; mkdir -p "$RDIR"
{ echo "# following の欄とヘッダーを読む（x589・\$0）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -n "$PWDIR" ] || { echo "⚠️ playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
VER="$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 100)"
[ -n "$VER" ] || { echo "⚠️ Chrome が CDP で応答しない。起動はしない。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
run_limited() { local lim="$1"; shift; "$@" & local pid=$! t0; t0=$(date +%s); while kill -0 "$pid" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }; sleep 2; done; wait "$pid" 2>/dev/null; }
SCRIPT="$RDIR/.x589-render.js"
cat > "$SCRIPT" <<'JS'
const fs = require('fs');
const { chromium } = require(process.env.PW_DIR + '/playwright-core');
const NF = new Set((JSON.parse(fs.readFileSync(process.env.NF, 'utf8')) || []).map(x => String(x).toLowerCase()));
(async () => {
  const b = await chromium.connectOverCDP('http://127.0.0.1:' + process.env.CDP_PORT);
  const ctx = b.contexts()[0] || (await b.newContext());
  const p = await ctx.newPage();
  try {
    console.log('## 1. プロフィールのヘッダー（実数）\n');
    await p.goto('https://x.com/heng_ji31590', { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(5000);
    const hdr = await p.evaluate(() => { const g = s => { const a = document.querySelector(s); return a ? a.innerText.replace(/\n/g, ' ') : null; }; return { following: g('a[href$="/following"]'), followers: g('a[href$="/verified_followers"]'), followersAll: g('a[href$="/followers"]') }; });
    console.log('```json\n' + JSON.stringify(hdr, null, 1) + '\n```\n');
    console.log('## 2. /following の欄（スクロール 14 回・ボタンの種類ごと）\n');
    await p.goto('https://x.com/heng_ji31590/following', { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(5000);
    const rows = new Map();
    for (let i = 0; i < 14; i++) {
      const got = await p.evaluate(() => Array.from(document.querySelectorAll('[data-testid=UserCell]')).map(c => {
        const a = Array.from(c.querySelectorAll('a[href^="/"]')).map(x => x.getAttribute('href')).find(h => /^\/[^/?#]+$/.test(h)) || '';
        const btns = Array.from(c.querySelectorAll('button,[role=button]')).map(x => (x.getAttribute('data-testid') || '?').replace(/^\d+/, 'ID') + ':' + (x.innerText || '').trim().slice(0, 8));
        return { h: a.slice(1).toLowerCase(), btns };
      }));
      for (const r of got) if (r.h && !rows.has(r.h)) rows.set(r.h, r.btns);
      await p.mouse.wheel(0, 2600); await p.waitForTimeout(1100);
    }
    const cat = {}; let nfIn = 0; const nfCat = {};
    for (const [h, btns] of rows) {
      const k = btns.length ? btns.filter(x => /follow/i.test(x)).join(' | ') || '(follow 系なし:' + btns.join(',') + ')' : '(ボタンなし)';
      cat[k] = (cat[k] || 0) + 1;
      if (NF.has(h)) { nfIn++; nfCat[k] = (nfCat[k] || 0) + 1; }
    }
    console.log('欄の数: ' + rows.size + ' ／ そのうち「フォローしていないと覚えている」: ' + nfIn + '\n');
    console.log('### 全部の欄のボタン（種類 → 数）\n```text'); Object.entries(cat).sort((a, b) => b[1] - a[1]).slice(0, 12).forEach(([k, v]) => console.log(v + '  ' + k)); console.log('```\n');
    console.log('### 覚えている未フォローの欄のボタン（種類 → 数）\n```text'); Object.entries(nfCat).sort((a, b) => b[1] - a[1]).slice(0, 12).forEach(([k, v]) => console.log(v + '  ' + k)); console.log('```');
  } catch (e) { console.log('⚠️ ' + String(e).slice(0, 200)); } finally { await p.close(); await b.close().catch(() => {}); }
})();
JS
RES="$RDIR/.x589-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" NF="$W/data/follow-balance-notfollowing.json" run_limited 200 node "$SCRIPT" > "$RES" 2>&1; RC=$?
echo "終了コード **$RC**" >> "$OUT"; echo >> "$OUT"
if [ -s "$RES" ]; then perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g' "$RES" >> "$OUT"; else echo "⚠️ 出力が空（$RC）" >> "$OUT"; fi
rm -f "$SCRIPT" "$RES"; echo >> "$OUT"; echo "LLM 不使用。**\$0/回**。" >> "$OUT"; head -c 300 "$OUT"; exit 0
