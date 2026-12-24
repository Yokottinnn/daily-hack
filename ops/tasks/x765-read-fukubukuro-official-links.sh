#!/bin/bash
# x765（2026-12-25・読むだけ・$0）: 福袋まとめの写真づくりのため、macaroni の福袋 2027 まとめの「公式サイト」リンク（ブランドごと）を一覧にする。ブランド名（直前の見出し）と、リンク先アドレス（公式ドメインか）を出す。何も押さない・画像は取らない（次のタスクで取る）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x765-read-fukubukuro-official-links.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋の公式リンク（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x765.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const p = await b.contexts()[0].newPage();
try {
  await p.goto('https://macaro-ni.jp/178912', { waitUntil: 'domcontentloaded', timeout: 30000 });
  await p.waitForTimeout(5000);
  const rows = await p.evaluate(() => {
    const out = []; let cur = '';
    const walker = document.querySelectorAll('h2,h3,h4,a');
    for (const el of walker) {
      if (/^H[234]$/.test(el.tagName)) { cur = (el.innerText || '').trim().slice(0, 50); continue; }
      const t = (el.innerText || '').trim();
      if (/公式サイト|予約・購入/.test(t) && el.href) out.push(cur + ' | ' + el.href);
    }
    return out;
  });
  console.log('リンク数 ' + rows.length);
  [...new Set(rows)].slice(0, 80).forEach(r => console.log('- ' + r.slice(0, 200)));
} catch (e) { console.log('失敗: ' + String(e).slice(0, 150)); } finally { await p.close().catch(() => {}); await b.close().catch(() => {}); }
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
