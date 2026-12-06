#!/bin/bash
# x619（2026-12-06・読むだけ・$0）: 東京都交通局「各駅乗降人員一覧」（2025年4月〜2026年3月）から、大江戸線の駅の乗降人員を読む。レビューのコメント「丸の内線と大江戸線とそのほかの線のランキング」に使う。保存はしない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x619-read-toei-oedo-stations.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
{ echo "# 都営の各駅乗降人員（大江戸線）（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"; echo; } > "$OUT"
[ -n "$PWDIR" ] || { echo "playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
S="$RDIR/.x619.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
await p.goto('https://www.kotsu.metro.tokyo.jp/subway/kanren/passengers.html', { waitUntil: 'domcontentloaded', timeout: 25000 });
await p.waitForTimeout(3500);
console.log('題名: ' + await p.title());
const info = await p.evaluate(() => {
  const tables = [...document.querySelectorAll('table')].map(t => ({ cap: (t.caption ? t.caption.textContent : '').trim().slice(0, 60), rows: [...t.querySelectorAll('tr')].map(tr => [...tr.children].map(c => c.textContent.trim().replace(/\s+/g, ' ')).join(' | ')) }));
  const links = [...document.querySelectorAll('a[href]')].map(a => a.href + ' ' + (a.textContent || '').trim().slice(0, 40)).filter(x => /passenger|乗降|xls|pdf|csv/i.test(x)).slice(0, 20);
  return { tables: tables.map(t => ({ cap: t.cap, n: t.rows.length, head: t.rows.slice(0, 3), oedo: t.rows.slice(0, 60) })), links };
});
console.log('表 ' + info.tables.length + ' 個');
info.tables.forEach((t, i) => { if (i < 3 || i > 6) return; console.log(`\n## 表 ${i}（${t.cap}）${t.n} 行\n先頭: ${t.head.join(' // ')}`); t.oedo.forEach(r => console.log('  ' + r)); });
console.log('\nリンク（乗降・資料）:'); info.links.forEach(l => console.log('  ' + l));
await p.close().catch(() => {}); await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" > "$RDIR/.x619-res.md" 2>&1 &
PID=$!; t0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge 150 ] && { kill "$PID" 2>/dev/null; echo "⚠️ 150 秒で打ち切り" >> "$OUT"; break; }; sleep 3; done
[ -s "$RDIR/.x619-res.md" ] && cat "$RDIR/.x619-res.md" >> "$OUT" || echo "⚠️ 出力が空" >> "$OUT"
rm -f "$S" "$RDIR/.x619-res.md"; head -c 300 "$OUT"; exit 0
