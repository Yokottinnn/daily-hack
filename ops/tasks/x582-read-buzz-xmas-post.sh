#!/bin/bash
# **x582（2026-12-05・読むだけ・LLM 不使用・$0）: 利用者「この自分の投稿がバズっている理由を分析して」。クリスマスマーケット 8 会場の投稿（12/5 0:17 に出した・id 末尾 …8378888413）。**
# 投稿ページの本文・数字・返信・引用と、自分のプロフィールの直近の投稿の数字を読む。何も押さない・書かない。他人のハンドルは伏せる。分析用の画面（アナリティクス）は数字の行だけ抜く。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x582-read-buzz-xmas-post.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
{ echo "# バズった投稿を読む（x582・\$0）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
PWDIR=""; for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -n "$PWDIR" ] || { echo "⚠️ playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
VER="$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 100)"
[ -n "$VER" ] || { echo "⚠️ Chrome が CDP で応答しない。起動はしない。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
run_limited() { local lim="$1"; shift; "$@" & local pid=$! t0; t0=$(date +%s); while kill -0 "$pid" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }; sleep 2; done; wait "$pid" 2>/dev/null; }
SCRIPT="$RDIR/.x582-render.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const ID = '2128871128378888413';
const hide = s => String(s || '').replace(/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/g, '@<伏せ>').replace(/https:\/\/t\.co\/\S+/g, '<URL>');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
try {
  console.log('## 1. 投稿ページ\n');
  await p.goto(`https://x.com/heng_ji31590/status/${ID}`, { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForTimeout(5000);
  const main = await p.evaluate(() => {
    const a = document.querySelector('article');
    if (!a) return null;
    const t = a.querySelector('[data-testid="tweetText"]');
    const g = a.querySelector('[role="group"]');
    return { time: (a.querySelector('time') || {}).dateTime || '', text: t ? t.innerText : '', group: g ? g.getAttribute('aria-label') : '', imgs: a.querySelectorAll('[data-testid="tweetPhoto"]').length, views: [...a.querySelectorAll('a[href*="/analytics"]')].map(x => x.innerText).join(' | ') };
  });
  console.log('```json\n' + hide(JSON.stringify(main, null, 1)).slice(0, 2500) + '\n```\n');
  // 返信を読む
  for (let i = 0; i < 3; i++) { await p.mouse.wheel(0, 1600); await p.waitForTimeout(1500); }
  const replies = await p.evaluate((ID) => [...document.querySelectorAll('article')].slice(1, 25).map(a => { const t = a.querySelector('[data-testid="tweetText"]'); const g = a.querySelector('[role="group"]'); const m = (g && g.getAttribute('aria-label')) || ''; const u = (a.querySelector('[data-testid="User-Name"]') || {}).innerText || ''; return { who: u.split('\n').slice(0, 1).join('') ? '<伏せ>' : '', text: t ? t.innerText.slice(0, 140) : '(本文なし)', m }; }), ID);
  console.log('## 2. 返信（上から 24 件まで・投稿者は伏せる）\n');
  replies.forEach((r, i) => console.log(`- ${i + 1}. ${hide(r.text).replace(/\n/g, ' ')} ／ ${r.m}`));
  console.log('\n## 3. 引用\n');
  await p.goto(`https://x.com/heng_ji31590/status/${ID}/quotes`, { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(4500);
  const qs = await p.evaluate(() => [...document.querySelectorAll('article')].slice(0, 12).map(a => { const t = a.querySelector('[data-testid="tweetText"]'); return t ? t.innerText.slice(0, 140) : ''; }).filter(Boolean));
  console.log(qs.length ? qs.map((q, i) => `- ${i + 1}. ${hide(q).replace(/\n/g, ' ')}`).join('\n') : '（引用 0 件・または読めなかった）');
  console.log('\n## 4. アナリティクス（数字の行だけ）\n');
  await p.goto(`https://x.com/heng_ji31590/status/${ID}/analytics`, { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(5000);
  const an = await p.evaluate(() => document.body.innerText.split('\n').map(s => s.trim()).filter(s => s && s.length <= 30 && /[0-9]/.test(s) || /インプレッション|エンゲージメント|プロフィール|フォロー|詳細|リンク|いいね|リポスト|ブックマーク|返信|表示/.test(s) && s.length <= 20).slice(0, 60));
  console.log('```text\n' + hide(an.join('\n')) + '\n```\n');
  console.log('## 5. 自分のプロフィールの直近の投稿（比較用・本文は先頭 50 字）\n');
  await p.goto('https://x.com/heng_ji31590', { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(5000);
  for (let i = 0; i < 6; i++) { await p.mouse.wheel(0, 1800); await p.waitForTimeout(1300); }
  const tl = await p.evaluate(() => [...document.querySelectorAll('article')].slice(0, 40).map(a => { const t = a.querySelector('[data-testid="tweetText"]'); const g = a.querySelector('[role="group"]'); const link = [...a.querySelectorAll('a[href*="/status/"]')].map(x => x.getAttribute('href')).find(h => /heng_ji31590\/status\/\d+$/.test(h)) || ''; return { id: (link.split('/status/')[1] || ''), time: (a.querySelector('time') || {}).dateTime || '', text: t ? t.innerText.slice(0, 50).replace(/\n/g, ' ') : '', m: g ? g.getAttribute('aria-label') : '', pin: /固定/.test(a.innerText.slice(0, 40)) }; }));
  tl.forEach(r => console.log(`- ${r.time.slice(0, 16)} ${r.pin ? '[固定] ' : ''}${hide(r.text)} ／ ${r.m} ／ ${r.id.slice(-6)}`));
  console.log(`\n---\n投稿 ${tl.length} 件を読んだ`);
} catch (e) { console.log('⚠️ ' + String(e).slice(0, 200)); } finally { await p.close(); await b.close().catch(() => {}); }
JS
RES="$RDIR/.x582-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" run_limited 200 node "$SCRIPT" > "$RES" 2>&1; RC=$?
echo "終了コード **$RC**" >> "$OUT"; echo >> "$OUT"
if [ -s "$RES" ]; then cat "$RES" >> "$OUT"; else echo "⚠️ 出力が空（$RC）" >> "$OUT"; fi
rm -f "$SCRIPT" "$RES"; echo >> "$OUT"; echo "LLM 不使用。**\$0/回**。" >> "$OUT"; head -c 300 "$OUT"; exit 0
