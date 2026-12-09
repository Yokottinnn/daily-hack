#!/bin/bash
# x639（2026-12-09・読むだけ・$0）: おせち2027（12/8）の 2 通目が出ていない件の続き。① 自分のプロフィールの投稿（直近）を読んで、おせち・築地・DAIBAKUSHOW の本文が何本あるか（二重投稿の確認）と、各投稿の status ID・返信の有無 ② キューの 12/6〜12/9 の予約の状態（status・x_tweet_id・last_result）。何も押さない・LLM 不使用・他人のハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="$RDIR/x639-read-timeline-and-queue.md"; PORT="${CDP_PORT:-18810}"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
mkdir -p "$RDIR"
echo "# 投稿のタイムラインとキュー（$(date '+%Y-%m-%d %H:%M:%S') JST・読むだけ・\$0）" > "$OUT"
echo >> "$OUT"; echo "## 1. キューの予約（12/6〜12/9）" >> "$OUT"; echo '```' >> "$OUT"
"$NODE_BIN" -e '
const fs=require("fs");const q=JSON.parse(fs.readFileSync(process.argv[1]+"/post_queue.json","utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts||[]);
for(const e of rows){if(!e||!/^x-(blog|news|poikatsu|analogy)-2026120[6-9]/.test(String(e.id)))continue;
 const lr=e.last_result||{};const ch=(e.thread_chain||[]).map(c=>c.x_tweet_id||"-").join(",");
 console.log(e.id,"| status",e.status,"| x_tweet_id",e.x_tweet_id||"-","| chain",ch,"| last",lr.ok===undefined?"-":(lr.ok?"ok":("NG "+(lr.step||""))));}' "$D" >> "$OUT" 2>&1
echo '```' >> "$OUT"
PWDIR=""
for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
if [ -z "$PWDIR" ] || [ -z "$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 20)" ]; then echo "playwright-core か Chrome(CDP) が無い。タイムラインは読めない" >> "$OUT"; head -c 300 "$OUT"; exit 0; fi
SCRIPT="$RDIR/.x639-render.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
try {
  await p.goto('https://x.com/heng_ji31590/with_replies', { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForTimeout(5000);
  const seen = new Map();
  for (let i = 0; i < 9; i++) {
    const arts = await p.evaluate(() => Array.from(document.querySelectorAll('article')).map(a => {
      const link = Array.from(a.querySelectorAll('a[href*="/status/"]')).map(x => x.getAttribute('href')).find(h => /\/heng_ji31590\/status\/\d+$/.test(h || '')) || '';
      const t = (a.querySelector('[data-testid="tweetText"]') || {}).innerText || '';
      const tm = (a.querySelector('time') || {}).dateTime || '';
      const reply = /返信先|Replying to/.test(a.innerText.slice(0, 200));
      return { id: (link.match(/(\d+)$/) || [])[1] || '', text: t.slice(0, 70).replace(/\n/g, ' / '), time: tm, reply };
    }));
    for (const a of arts) if (a.id && !seen.has(a.id)) seen.set(a.id, a);
    await p.evaluate(() => window.scrollBy(0, 2200)); await p.waitForTimeout(1600);
  }
  const rows = [...seen.values()].sort((x, y) => (y.time || '').localeCompare(x.time || ''));
  console.log('## 2. 自分の投稿と返信（新しい順・読めた ' + rows.length + ' 件）\n```');
  for (const r of rows.slice(0, 40)) console.log((r.time || '').slice(5, 16).replace('T', ' ') + 'Z ' + r.id + (r.reply ? ' [返信]' : '') + ' ' + r.text.replace(/@[A-Za-z0-9_]{2,15}/g, m => m === '@heng_ji31590' ? m : '@<伏せ>'));
  console.log('```');
  const hit = k => rows.filter(r => r.text.includes(k)).length;
  console.log('\n- 「おせち2027、売れ筋は8品よ」を含む投稿: ' + hit('おせち2027、売れ筋') + ' 本 ／ 「築地場外市場の年末の買い出し」: ' + hit('築地場外市場の年末') + ' 本 ／ 「DAIBAKUSHOW」: ' + hit('DAIBAKUSHOW') + ' 本');
} catch (e) { console.log('開けない: ' + String(e).slice(0, 160)); } finally { await p.close(); }
await b.close().catch(() => {});
JS
RES="$RDIR/.x639-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" "$NODE_BIN" "$SCRIPT" > "$RES" 2>&1 &
PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 150 ] && { kill "$PID" 2>/dev/null; echo "150 秒で打ち切り" >> "$RES"; break; }; sleep 2; done
echo >> "$OUT"; cat "$RES" >> "$OUT" 2>/dev/null; rm -f "$SCRIPT" "$RES"
echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"
head -c 300 "$OUT"; exit 0
