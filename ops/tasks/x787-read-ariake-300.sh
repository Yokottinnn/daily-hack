#!/bin/bash
# x787（2026-12-29・読むだけ・$0）: 有明ガーデンの新春300本引きの公式ページを読み直す（整理券のサイトが公開済みか・日程・参加費）。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x787-read-ariake-300.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 有明ガーデン 新春300本引き（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x787.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const p = await b.contexts()[0].newPage();
try {
  await p.goto('https://ariake.shopping-sumitomo-rd.com/event/5961/', { waitUntil: 'domcontentloaded', timeout: 30000 });
  await p.waitForTimeout(3500);
  const r = await p.evaluate(() => ({ t: document.title, lines: document.body.innerText.split('\n').map(s => s.trim()).filter(s => s.length >= 4 && s.length < 160), links: [...document.querySelectorAll('a')].filter(a => /整理券|WEB|予約|詳細|300/.test(a.innerText)).map(a => a.innerText.trim().slice(0, 40) + ' | ' + a.href.slice(0, 160)) }));
  console.log('題名: ' + r.t);
  const KEY = /300|整理券|WEB|1\/|1月|5,000|6,000|等|先着|公開|終了|受付/;
  console.log('該当の行'); [...new Set(r.lines.filter(l => KEY.test(l)))].slice(0, 40).forEach(l => console.log('- ' + l));
  console.log('リンク'); [...new Set(r.links)].slice(0, 15).forEach(l => console.log('* ' + l));
} catch (e) { console.log('失敗: ' + String(e).slice(0, 120)); } finally { await p.close().catch(() => {}); await b.close().catch(() => {}); }
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
