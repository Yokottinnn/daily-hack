#!/bin/bash
# x697（2026-12-13）: (1) 時刻の補正（x696）を入れたあとの返信ジョブ comment-warmup を 1 回起動し、候補が出て返信できたかをログで読む（返信は確認なしで出してよい決まり・文面生成は従来どおりの API 課金）。(2) ボン・ジョヴィの公式（Udo Artists）の画像を取る。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; L="$W/logs"; OUT="$RDIR/x697-comment-and-bonjovi.md"; D="$RDIR/board/artist2027"; mkdir -p "$RDIR" "$D"
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
red() { sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' | cut -c1-210; }
curl -sL -m 40 -A "$UA" -o "$D/bonjovi.jpg" "https://www.udo.jp/media/97qOKkvr4JGc51tuAIfudezoxzuS8IYk0HuO9sHD.jpg?d=1500"
launchctl kickstart -k "gui/$(id -u)/ai.openclaw.comment-warmup" >/dev/null 2>&1
sleep 270
{ echo "# 返信の再開（$(date '+%F %T') JST）"; echo
echo "## ボン・ジョヴィの公式画像"; echo '```'; printf 'bonjovi.jpg %s bytes %s\n' "$(wc -c < "$D/bonjovi.jpg" | tr -d ' ')" "$(file -b "$D/bonjovi.jpg" | cut -c1-70)"; echo '```'; echo
echo "## comment-warmup（起動後）"; echo '```'; tail -25 "$L/comment-warmup.log" | red; echo '```'; echo
echo "## comment-orchestrator"; echo '```'; tail -25 "$L/comment-orchestrator.log" 2>/dev/null | red; echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
