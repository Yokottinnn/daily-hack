#!/bin/bash
# x651（2026-12-11・読むだけ・$0）: 返信を出す post-comment.js も、X の新しい投稿画面（testid が消えた）で落ちるかを、コードの中の selector から読む。① 旧 testid を使う行 ② 返信に使うほかのスクリプト（引用・返信系）の旧 testid の使用数。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"
OUT="$RDIR/x651-read-post-comment-selectors.md"; mkdir -p "$RDIR"
{ echo "# 返信スクリプトの旧 selector（$(date '+%F %T') JST・読むだけ・\$0）"; echo
echo "## 1. post-comment.js の旧 testid の行"; echo '```'
grep -n -E 'tweetTextarea_|tweetButton|attachments|altTextWrapper|data-testid="reply"|inline_reply|replyTextarea' "$W/scripts/post-comment.js" 2>&1 | cut -c1-230 | head -50
wc -l "$W/scripts/post-comment.js" 2>&1; echo '```'; echo
echo "## 2. 旧 tweetTextarea_ / tweetButton を使うスクリプト（件数）"; echo '```'
grep -l -E 'tweetTextarea_|tweetButton' "$W"/scripts/*.js 2>/dev/null | while read f; do echo "$(grep -c -E 'tweetTextarea_|tweetButton' "$f") $(basename "$f")"; done | sort -rn | head -30
echo '```'; } > "$OUT" 2>&1
head -c 400 "$OUT"; exit 0
