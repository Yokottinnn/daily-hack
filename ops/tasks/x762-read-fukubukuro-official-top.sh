#!/bin/bash
# x762（2026-12-24・読むだけ・$0）: 前回は検索（Bing）経由で公式ドメインの結果が取れなかった。今回は各社の公式トップを直接開き、ページの中の「福袋」「ハッピーバッグ」のリンクをたどって読む（深いアドレスは推測しない）。福袋のまとめ用。会社ごとに公式ドメインだけを許す（無印良品・スターバックス・カルディ・ニトリ・ヨドバシ・ルピシア）。検索で出た公式ドメインの先頭のページを開き、福袋・円・予約・発売・返品の行だけを抜き出す。何も押さない・買わない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x762-read-fukubukuro-official.md"; PORT="${CDP_PORT:-18810}"; mkdir -p "$RDIR"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
echo "# 各社の福袋の公式ページ（$(date '+%F %T') JST・読むだけ）" > "$OUT"
[ -z "$PWDIR" ] && { echo "playwright-core が無い" >> "$OUT"; exit 0; }
S="$RDIR/.x762.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const COS = [['無印良品','https://www.muji.com/jp/ja/store'],['スターバックス','https://www.starbucks.co.jp/'],['カルディコーヒーファーム','https://www.kaldi.co.jp/'],['ニトリ','https://www.nitori-net.jp/'],['ヨドバシカメラ','https://www.yodobashi.com/'],['ルピシア','https://www.lupicia.com/']];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const KEY = /福袋|ハッピーバッグ|[0-9,]+円|予約|発売|販売|返品|受付|抽選|締め切り|締切|完売/;
for (const [name, top] of COS) {
  const p = await ctx.newPage();
  console.log(`\n## ${name}（${top}）`);
  try {
    await p.goto(top, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(4000);
    const host = new URL(top).hostname.replace(/^www\./, '');
    const links = await p.evaluate((host) => [...document.querySelectorAll('a')].filter(a => /福袋|ハッピーバッグ|HAPPY ?BAG|初売/i.test((a.innerText || '') + (a.getAttribute('aria-label') || '') + (a.querySelector('img') ? (a.querySelector('img').alt || '') : ''))).map(a => a.href).filter(h => { try { return new URL(h).hostname.endsWith(host); } catch (_) { return false; } }), host);
    const uniq = [...new Set(links)].slice(0, 2);
    if (!uniq.length) { console.log('- トップに福袋のリンクなし'); continue; }
    console.log('- 開いたページ: ' + uniq[0]);
    await p.goto(uniq[0], { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(4000);
    const lines = await p.evaluate(() => (document.querySelector('main') || document.body).innerText.split('\n').map(s => s.trim()).filter(Boolean));
    const hit = [...new Set(lines.filter(l => KEY.test(l) && l.length < 140))].slice(0, 16);
    console.log(`- 読めた行 ${lines.length}・福袋の行 ${hit.length}`);
    hit.forEach(l => console.log('  - ' + l));
  } catch (e) { console.log('- 失敗: ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
PW_DIR="$PWDIR" CDP_PORT="$PORT" node "$S" >> "$OUT" 2>&1
rm -f "$S"; echo >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
