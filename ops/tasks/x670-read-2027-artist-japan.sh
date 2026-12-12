#!/bin/bash
# x670（2026-12-12・読むだけ・$0）: 2027 年に来日する海外の超有名アーティストのまとめ投稿の材料。検索で拾った公演（ブルーノ・マーズ／マルーン5／ボン・ジョヴィ／ラジオヘッド／TXT／オリヴィア・ディーン）の公式・報道ページを Mac で読み、日付・会場・チケットの状況の文を抜く。何も押さない・LLM 不使用。他人のハンドルは出さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x670-read-2027-artist-japan.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
S="$RDIR/.x670.mjs"
cat > "$S" <<'JS'
const urls = [
 ['ブルーノ・マーズ（報道）','https://realsound.jp/2026/06/post-2436387.html'],
 ['ブルーノ・マーズ（Metropolis）','https://metropolisjapan.com/events/bruno-mars-the-romantic-tour-tokyo-dome/'],
 ['マルーン5（報道）','https://hollywoodreporter.jp/music/220241/'],
 ['マルーン5（Metropolis）','https://metropolisjapan.com/events/maroon-5-tokyo-2027/'],
 ['ボン・ジョヴィ（報道）','https://hollywoodreporter.jp/news/228289/'],
 ['ボン・ジョヴィ（Metropolis）','https://metropolisjapan.com/events/bon-jovi-tokyo-2027/'],
 ['TOMORROW X TOGETHER（Metropolis）','https://metropolisjapan.com/events/tomorrow-x-together-tokyo-2027/'],
 ['まとめ（Metropolis）','https://metropolisjapan.com/international-artists-japan/'],
 ['オリヴィア・ディーン（Time Out）','https://www.timeout.com/tokyo/news/olivia-dean-is-bringing-her-the-art-of-loving-tour-to-yokohama-in-february-2027-111926'],
];
const strip = h => h.replace(/<script[\s\S]*?<\/script>/g,' ').replace(/<style[\s\S]*?<\/style>/g,' ').replace(/<[^>]+>/g,'\n').replace(/&nbsp;/g,' ').replace(/&amp;/g,'&').replace(/\n\s*\n+/g,'\n');
for (const [name,u] of urls) {
  console.log('## ' + name + '\n' + u);
  try {
    const r = await fetch(u, { headers: { 'user-agent': 'Mozilla/5.0' }, signal: AbortSignal.timeout(20000) });
    const t = strip(await r.text()); const lines = t.split('\n').map(x => x.trim()).filter(x => x.length > 6);
    console.log('HTTP ' + r.status + ' ／ 行数 ' + lines.length);
    const hit = lines.filter(x => /2027|2026年|チケット|発売|先行|会場|ドーム|Tokyo Dome|ticket|Saitama|Yokohama|Arena/i.test(x)).slice(0, 28);
    console.log('```text\n' + hit.map(x => x.slice(0, 230)).join('\n') + '\n```\n');
  } catch (e) { console.log('取れない: ' + String(e).slice(0, 120) + '\n'); }
}
JS
{ echo "# 2027 年の来日公演（$(date '+%F %T') JST・読むだけ・\$0）"; echo; } > "$OUT"
( "$NODE_BIN" "$S" >> "$OUT" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$OUT"; break; }; sleep 2; done )
rm -f "$S"; echo "LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
