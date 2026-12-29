#!/bin/bash
# x782（2026-12-29・読むだけ・$0）: 47都道府県の最低賃金（令和8年度 地域別最低賃金の改定結果）を、厚生労働省の公式ページから読む。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x782-read-saitei-chingin.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 最低賃金（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x782.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const p = await b.contexts()[0].newPage();
try {
  await p.goto('https://www.bing.com/search?q=' + encodeURIComponent('令和8年度 地域別最低賃金 改定 都道府県別 一覧 厚生労働省'), { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForTimeout(2500);
  const ls = await p.evaluate(() => [...document.querySelectorAll('li.b_algo h2 a')].map(a => [a.innerText.trim().slice(0, 60), a.href]));
  console.log('検索結果 ' + ls.length); ls.slice(0, 8).forEach(l => console.log('- ' + l[0] + ' | ' + l[1].slice(0, 120)));
  const cands = [];
  for (const [t, u] of ls.slice(0, 8)) { try { await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 }); } catch (e) { continue; } if (/mhlw\.go\.jp/.test(p.url())) { cands.push(p.url()); break; } }
  console.log('厚労省のページ: ' + (cands[0] || 'なし'));
  if (cands[0]) {
    await p.waitForTimeout(2500);
    const r = await p.evaluate(() => ({ t: document.title, lines: document.body.innerText.split('\n').map(s => s.trim()).filter(s => /北海道|青森|岩手|宮城|秋田|山形|福島|茨城|栃木|群馬|埼玉|千葉|東京|神奈川|新潟|富山|石川|福井|山梨|長野|岐阜|静岡|愛知|三重|滋賀|京都|大阪|兵庫|奈良|和歌山|鳥取|島根|岡山|広島|山口|徳島|香川|愛媛|高知|福岡|佐賀|長崎|熊本|大分|宮崎|鹿児島|沖縄/.test(s) && /[0-9]{3,4}/.test(s) && s.length < 80), links: [...document.querySelectorAll('a')].filter(a => /最低賃金|一覧|令和8年度/.test(a.innerText)).slice(0, 15).map(a => a.innerText.trim().slice(0, 40) + ' | ' + a.href.slice(0, 140)) }));
    console.log('題名: ' + r.t); console.log('都道府県の行 ' + r.lines.length); r.lines.slice(0, 60).forEach(l => console.log('* ' + l));
    console.log('リンク'); r.links.forEach(l => console.log('- ' + l));
  }
} catch (e) { console.log('失敗: ' + String(e).slice(0, 120)); } finally { await p.close().catch(() => {}); await b.close().catch(() => {}); }
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
