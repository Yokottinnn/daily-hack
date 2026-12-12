#!/bin/bash
# x662（2026-12-12・読むだけ・$0）: 返信を出す post-comment.js 全体を読み、新しい投稿画面（textarea 型）で動くかを机上で見る。何も実行しない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"
OUT="$RDIR/x662-read-post-comment.md"; mkdir -p "$RDIR"
{ echo "# post-comment.js 全体（$(date '+%F %T') JST・読むだけ）"; echo; echo '```js'; cut -c1-230 "$W/scripts/post-comment.js"; echo '```'; echo; echo "## run-publish.sh で post-comment を呼ぶ行"; echo '```'; grep -n -E 'post-comment|thread_chain|reply' "$W/scripts/run-publish.sh" | cut -c1-220 | head -30; echo '```'; } > "$OUT" 2>&1
head -c 200 "$OUT"; exit 0
