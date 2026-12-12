#!/bin/bash
# x671（2026-12-12・読むだけ・$0）: ① 有明・豊洲・お台場の 2027 年ライブ 6 本の公式ページで、いま（12/12）の申込の予定と状況を読む（過ぎた申込日を載せないため） ② 来日まとめ（Metropolis）の全文から、ほかの海外アーティストの日付・会場・料金を読む。検索で拾った公演（ブルーノ・マーズ／マルーン5／ボン・ジョヴィ／ラジオヘッド／TXT／オリヴィア・ディーン）の公式・報道ページを Mac で読み、日付・会場・チケットの状況の文を抜く。何も押さない・LLM 不使用。他人のハンドルは出さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x671-read-2027-artist-japan.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
S="$RDIR/.x671.mjs"
cat > "$S" <<'JS'
const urls = [
 ['【ライブ】ナム・ウヒョン','https://namwoohyun.jp/10th-anniversary-evergreen/'],
 ['【ライブ】ゲルぴよ FES.','https://w.pia.jp/t/gelpiyofes/'],
 ['【ライブ】S-POP LIVE','https://s-poplive.jp/'],
 ['【ライブ】雪花ラミィ','https://promesse-de-neige.hololivepro.com/'],
 ['【ライブ】NERD ODYSSEY','https://odyssey.nerd-creation.com/'],
 ['【ライブ】キズナアイ','https://ai-world2027.kizunaai.com/'],
 ['【来日】まとめ（全部）','https://metropolisjapan.com/international-artists-japan/'],
 ['【来日】オリヴィア・ディーン（Time Out）','https://www.timeout.com/tokyo/news/olivia-dean-is-bringing-her-the-art-of-loving-tour-to-yokohama-in-february-2027-111926'],
];
const strip = h => h.replace(/<script[\s\S]*?<\/script>/g,' ').replace(/<style[\s\S]*?<\/style>/g,' ').replace(/<[^>]+>/g,'\n').replace(/&nbsp;/g,' ').replace(/&amp;/g,'&').replace(/\n\s*\n+/g,'\n');
for (const [name,u] of urls) {
  console.log('## ' + name + '\n' + u);
  try {
    const r = await fetch(u, { headers: { 'user-agent': 'Mozilla/5.0' }, signal: AbortSignal.timeout(20000) });
    const t = strip(await r.text()); const lines = t.split('\n').map(x => x.trim()).filter(x => x.length > 6);
    console.log('HTTP ' + r.status + ' ／ 行数 ' + lines.length);
    const roundup = u.includes('international-artists-japan'); const hit = lines.filter(x => /2027|2026年|チケット|発売|先行|受付|申込|抽選|会場|ドーム|Tokyo Dome|ticket|Saitama|Yokohama|Arena|¥|円/i.test(x)).slice(0, roundup ? 150 : 40);
    console.log('```text\n' + hit.map(x => x.slice(0, 230)).join('\n') + '\n```\n');
  } catch (e) { console.log('取れない: ' + String(e).slice(0, 120) + '\n'); }
}
JS
{ echo "# 2027 年のライブ公式ページと来日まとめ（$(date '+%F %T') JST・読むだけ・\$0）"; echo; } > "$OUT"
( "$NODE_BIN" "$S" >> "$OUT" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 230 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$OUT"; break; }; sleep 2; done )
rm -f "$S"; echo "LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
