#!/bin/bash
# x744（2026-12-20・投稿しない）: 投稿スクリプトを X_DRYRUN で通して、入力欄・画像・ボタンの手前まで行けるか見る。ボタンは押さない。x654 と同じ作り。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"; OUT="$RDIR/x744-dryrun-post.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
IMGS="$(ls "$D"/x-xc-news-artists-2027/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
ALTF="$RDIR/.x744-alt.json"; printf '["dry-run alt 1","dry-run alt 2"]' > "$ALTF"
TXT="$(printf 'x744 dry-run' | base64 | tr -d '\n')"
{ echo "# 投稿の試し打ち（$(date '+%F %T') JST・投稿しない）"; echo; echo "画像: ${IMGS:-なし}" | sed "s#$HOME#~#g"; echo '```'; } > "$OUT"
( cd "$W" && X_DRYRUN=1 ALT_TEXTS_FILE="$ALTF" "$NODE_BIN" scripts/post-via-playwright.js "$TXT" "$IMGS" > "$RDIR/.x744-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$RDIR/.x744-dry.txt"; break; }; sleep 2; done )
tail -c 2500 "$RDIR/.x744-dry.txt" | sed "s#$HOME#~#g" >> "$OUT"; rm -f "$RDIR/.x744-dry.txt" "$ALTF"
echo '```' >> "$OUT"; echo "投稿していない（X_DRYRUN）。LLM 不使用・\$0。" >> "$OUT"
head -c 600 "$OUT"; exit 0
