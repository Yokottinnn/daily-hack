#!/bin/bash
# **東京ユナイテッド「真冬の夏祭り」（2027年1月）の会場と、ららぽーと豊洲のイベント一覧を読む（t1381）。** 読むだけ・LLM 不使用・$0／回・$0／日・$0／月。
# 2026-11-30 blog3 の湾岸ニュース。クラウドからは tokyo-united.jp に届かず、ららぽーと豊洲のページはトップへ飛ばされるので、Mac の Chrome（CDP）で Cookie の無い新しいコンテキストで開く。
# ① tokyo-united.jp のトップ・ニュース一覧から「真冬」「夏祭り」を含むリンクを拾い、本文を 1 ページ 4000 字まで出す（URL は推測で組まない）。
# ② X の検索「真冬の夏祭り 東京ユナイテッド」の上位を syndication で本文・日付まで確かめる。
# ③ ららぽーと豊洲のイベント一覧の題名・期間・リンクを 40 件まで出す。ログインの要るページは開かない。200 秒で打ち切る。

set -uo pipefail
TASK=t1381
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TASK-tubc-mafuyu-lalaport-events.md"
PORT="${CDP_PORT:-18810}"
mkdir -p "$RDIR"

{
  echo "# 東京ユナイテッド「真冬の夏祭り」とららぽーと豊洲のイベント一覧（$TASK・**\$0**）"
  echo ""
  echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"
  echo ""
} > "$OUT"

PWDIR=""
for d in "$HOME/.openclaw/workspace/node_modules" "$HOME/openclaw/node_modules"; do
  if [ -d "$d/playwright-core" ]; then PWDIR="$d"; break; fi
done
if [ -z "$PWDIR" ]; then
  echo "⚠️ **\`playwright-core\` がどちらにも無い。** ここで止める（最上位ルール 20）。" >> "$OUT"
  cat "$OUT"; exit 0
fi
VER="$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 200)"
if [ -z "$VER" ]; then
  echo "- ⚠️ **Chrome が CDP（$PORT）で応答しない。** ここで止める。" >> "$OUT"
  cat "$OUT"; exit 0
fi
echo "- Chrome: **CDP $PORT で応答あり**" >> "$OUT"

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

SCRIPT="$RDIR/.$TASK.mjs"
cat > "$SCRIPT" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = await b.newContext({ viewport: { width: 1366, height: 900 } });   // Cookie なし
const p = await ctx.newPage();
const t0 = Date.now();
const left = () => 190000 - (Date.now() - t0);
async function open(url) {
  try {
    await p.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(3000);
    console.log(`- 開けた: ${url}（題名「${(await p.title()).slice(0, 60)}」・着いた先 ${p.url()}）`);
    return true;
  } catch (e) { console.log(`- ⚠️ 開けない: ${url}: ${String(e).slice(0, 120)}`); return false; }
}
const links = () => p.evaluate(() => [...document.querySelectorAll('a')].map((a) => ({ h: a.href, t: (a.innerText || '').replace(/\s+/g, ' ').trim().slice(0, 140) })));

// ① 東京ユナイテッド
console.log('\n## ① 東京ユナイテッドの公式サイト');
const seen = new Set(); const cand = [];
for (const u of ['https://tokyo-united.jp/', 'https://tokyo-united.jp/news/']) {
  if (left() < 140000) break;
  if (!(await open(u))) continue;
  for (const l of await links()) if (/真冬|夏祭り/.test(l.t + l.h) && !seen.has(l.h)) { seen.add(l.h); cand.push(l); }
}
console.log(`- 「真冬」「夏祭り」を含むリンク: ${cand.length}`);
for (const c of cand.slice(0, 8)) console.log(`  - ${c.t} — ${c.h}`);
for (const c of cand.slice(0, 2)) {
  if (left() < 110000) break;
  if (!(await open(c.h))) continue;
  const tx = await p.evaluate(() => (document.querySelector('main, article') || document.body).innerText.replace(/\n{2,}/g, '\n'));
  console.log('\n```text\n' + tx.slice(0, 4000) + '\n```');
}

// ② X
console.log('\n## ② X の検索「真冬の夏祭り 東京ユナイテッド」');
if (left() > 90000) {
  try {
    await p.goto(`https://x.com/search?q=${encodeURIComponent('真冬の夏祭り 東京ユナイテッド')}&src=typed_query&f=live`, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(4500);
    const ids = await p.evaluate(() => [...document.querySelectorAll('article')].slice(0, 6).map((a) => ([...a.querySelectorAll('a[href*="/status/"]')].map((x) => x.getAttribute('href')).find((h) => /\/status\/\d+$/.test(h)) || '').split('/status/')[1]).filter(Boolean));
    console.log(`- 見えた投稿: ${ids.length}（未ログインだと 0 になりうる）`);
    for (const id of [...new Set(ids)].slice(0, 5)) {
      try {
        const j = await (await fetch(`https://cdn.syndication.twimg.com/tweet-result?id=${id}&lang=ja&token=a`)).json();
        console.log(`- X ${id} @${j.user?.screen_name} ${String(j.created_at).slice(0, 10)} ${(j.text || '').replace(/\s+/g, ' ').slice(0, 260)}`);
      } catch { console.log(`- X ${id} ⚠️ syndication 失敗`); }
    }
  } catch (e) { console.log(`- ⚠️ X 検索失敗: ${String(e).slice(0, 100)}`); }
}

// ③ ららぽーと豊洲
console.log('\n## ③ ららぽーと豊洲のイベント一覧');
if (left() > 25000 && (await open('https://mitsui-shopping-park.com/urban/toyosu/event/'))) {
  const items = await p.evaluate(() => [...document.querySelectorAll('a')].filter((a) => /\/urban\/toyosu\/(event|news)\/.+/.test(a.href)).map((a) => ({ h: a.href, t: (a.innerText || '').replace(/\s+/g, ' ').trim().slice(0, 160) })).filter((x) => x.t));
  const uniq = [...new Map(items.map((x) => [x.h, x])).values()];
  console.log(`- 件数: ${uniq.length}`);
  for (const it of uniq.slice(0, 40)) console.log(`  - ${it.t} — ${it.h}`);
}
console.log(`\n---\n経過 ${Math.round((Date.now() - t0) / 1000)} 秒`);
await ctx.close().catch(() => {});
process.exit(0);
JS
RES="$RDIR/.$TASK-res.txt"
PW_DIR="$PWDIR" CDP_PORT="$PORT" run_limited 205 node "$SCRIPT" > "$RES" 2>&1
echo "rc=$?" >> "$OUT"
cat "$RES" >> "$OUT"
head -c 12000 "$OUT"
