#!/bin/bash
# x763（2026-12-24・読むだけ・$0）: 福袋まとめ（20 社ぶんを目標）のために、福袋 2027 を多数まとめている記事（検索で見つかった macaroni・マネー系メディア・口コミ記事）の本文から、ブランド名・価格・中身・予約や抽選の日付の行を読む。各社の公式で確かめる前の「候補の洗い出し」。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x763-read-fukubukuro-roundups.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 福袋 2027 のまとめ記事（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x763.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const URLS = ['https://macaro-ni.jp/178912','https://macaro-ni.jp/178912?page=2','https://macaro-ni.jp/178912?page=3','https://macaro-ni.jp/178912?page=4','https://macaro-ni.jp/179466','https://limo.media/articles/-/144577?page=1','https://tokubai.co.jp/news/articles/10319','https://report.iko-yo.net/articles/35270'];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const KEY = /福袋|ハッピーバッグ|HAPPY BAG|[0-9,]+円|予約|抽選|発売|販売|中身|入り|セット|税込/;
for (const u of URLS) {
  const p = await ctx.newPage();
  console.log('\n## ' + u);
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(3500);
    const t = await p.title();
    const lines = await p.evaluate(() => (document.querySelector('article') || document.querySelector('main') || document.body).innerText.split('\n').map(s => s.trim()).filter(Boolean));
    const hit = lines.filter(l => KEY.test(l) && l.length >= 6 && l.length < 130);
    console.log(`- タイトル: ${t.slice(0, 60)}／読めた行 ${lines.length}・該当 ${hit.length}`);
    hit.slice(0, 70).forEach(l => console.log('  - ' + l));
  } catch (e) { console.log('- 失敗: ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
