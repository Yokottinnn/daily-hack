#!/bin/bash
# x758（2026-12-22・読むだけ・$0）: post_queue.json を書き換えるスクリプトの一覧と、書き方（読み込み→全体を書き戻す形か）、12:10〜12:20 と 18:25〜18:35 に動いていたジョブのログを読む。何も書かない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; OUT="$RDIR/x758-read-queue-writers.md"; mkdir -p "$RDIR"
{ echo "# post_queue.json を書くもの（$(date '+%F %T') JST・読むだけ）"; echo; echo "## 書き込みのあるスクリプト（writeFileSync / rename を含むもの）"; echo '```'
grep -la "post_queue.json" "$W"/scripts/*.js "$W"/scripts/lib/*.js "$W"/lib/*.js 2>/dev/null | while read -r f; do n=$(grep -ac "writeFileSync\|renameSync" "$f"); echo "$n  $(basename "$f")"; done | sort -rn | head -25
echo '```'; echo; echo "## 12:10〜12:20 と 18:25〜18:35 に更新されたログ（ログの名前と最終更新）"; echo '```'
for f in "$W"/logs/*.log; do m=$(stat -f '%Sm' -t '%H:%M' "$f" 2>/dev/null); case "$m" in 12:1[0-9]|12:20|18:2[5-9]|18:3[0-5]) echo "$m $(basename "$f")";; esac; done | sort | head -30
echo '```'; echo; echo "## queue-manager の書き込み方（先頭 30 行・書く部分）"; echo '```'
grep -an "writeFileSync\|renameSync\|lock\|flock" "$W/scripts/queue-manager.js" 2>/dev/null | head -12 | cut -c1-160
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
