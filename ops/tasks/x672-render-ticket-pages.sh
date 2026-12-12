#!/bin/bash
# x672（2026-12-12・読むだけ・$0）: 通常の取得では中身が出なかった公式ページ（JS で描く）を、Mac の自動操作用 Chrome で開いて文字を読む。申込・発売の日付と料金の行だけ抜く。何も押さない・LLM 不使用。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x672-render-ticket-pages.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
echo "# 描いて読む（$(date '+%F %T') JST・読むだけ・\$0）" > "$OUT"; echo >> "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -z "$PWDIR" ] || [ -z "$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 20)" ] && { echo "playwright-core か Chrome(CDP) が無い" >> "$OUT"; head -c 200 "$OUT"; exit 0; }
S="$RDIR/.x672.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const urls = [
 ['雪花ラミィ','https://promesse-de-neige.hololivepro.com/'],
 ['NERD ODYSSEY','https://odyssey.nerd-creation.com/'],
 ['キズナアイ','https://ai-world2027.kizunaai.com/'],
 ['ゲルぴよ FES.（ぴあ）','https://w.pia.jp/t/gelpiyofes/'],
 ['S-POP LIVE','https://s-poplive.jp/'],
 ['ラジオヘッド','https://radiohead2027.jp/'],
 ['オリヴィア・ディーン（Time Out）','https://www.timeout.com/tokyo/news/olivia-dean-is-bringing-her-the-art-of-loving-tour-to-yokohama-in-february-2027-111926'],
 ['IU（Metropolis まとめ内）','https://metropolisjapan.com/international-artists-japan/'],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
for (const [name, u] of urls) {
  console.log('## ' + name + '\n' + u);
  const p = await ctx.newPage();
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(6500);
    const t = await p.evaluate(() => document.body.innerText || '');
    const lines = t.split('\n').map(x => x.trim()).filter(x => x.length > 3);
    const isIU = u.includes('international'); const isOD = u.includes('olivia');
    const re = isIU ? /IU|Olivia|Radiohead|Seal|Megadeth|Vulfpeck|Charlie Puth|Katseye|Dave Matthews/ : /受付|先行|一般|発売|抽選|先着|締切|までの|〜|～|¥|円|2026年|2027|12月|1月|2月|ticket|Tickets|on sale|general|K-Arena|February|Feb|2027/i;
    const hit = lines.filter(x => re.test(x)).slice(0, isIU ? 40 : 45);
    console.log('行数 ' + lines.length + '\n```text\n' + hit.map(x => x.slice(0, 200)).join('\n') + '\n```\n');
  } catch (e) { console.log('取れない: ' + String(e).slice(0, 120) + '\n'); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
( PW_DIR="$PWDIR" CDP_PORT="$PORT" "$NODE_BIN" "$S" >> "$OUT" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 240 ] && { kill "$PID" 2>/dev/null; echo "240 秒で打ち切り" >> "$OUT"; break; }; sleep 2; done )
rm -f "$S"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
