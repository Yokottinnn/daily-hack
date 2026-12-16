#!/bin/bash
# x737（2026-12-16・$0）: 利用者が指した他人の投稿（2132951333271416833・Kindle まとめ買いのポイント黒字の報告）へ、返信を 1 件出す。返信は確認なしで出してよい決まり（2026-11-11）。文面は tone-gate（reply-tone-check）を通した（block・warn とも無し）。他人のハンドルは伏せる。
POST_APPROVAL_QUOTE="このとうこうにいいかんじの返信しておいて"
POST_APPROVAL_AT="2026-12-16 JST（チャット）"
POST_SET_KEY="reply-hamuji-kindle-1216"
set -uo pipefail
W="$HOME/.openclaw/workspace"; RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x737-reply-hamuji-kindle.md"; mkdir -p "$RDIR"
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
TARGET="https://x.com/hamhamuuu77/status/2132951333271416833"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s#x\.com/hamhamuuu77/#x.com/<伏せ>/#g'; }
{ echo "# 返信を出す（$(date '+%F %T') JST・\$0）"; echo '```'
git -C "$REPO" fetch -q origin main 2>/dev/null
TXT="$(git -C "$REPO" show origin/main:scripts/image-review/posts.json | "$NODE_BIN" -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const t=JSON.parse(s)["reply-hamuji-kindle-1216"];process.stdout.write(Array.isArray(t)&&t[0]?t[0]:"")})')"
case "$TXT" in *"4,909pt"*) echo "文面: $TXT（${#TXT} 文字）";; *) echo "文面が取れない・版が違う。出さない"; echo '```'; exit 0;; esac
cd "$W" || exit 0
PC="scripts/post-comment.js"
R="$("$NODE_BIN" "$PC" "$(printf '%s' "$TXT" | base64)" "$TARGET" "null" 2>&1)"; RC=$?
printf '%s\n' "$R" | tail -3 | cut -c1-400 | clean
echo "rc=$RC"
echo '```'; echo; echo "**返信 1 件だけ。LLM 不使用（\$0）。**"
} > "$OUT" 2>&1
grep -E '文面|rc=|ok' "$OUT" | head -4 | clean
exit 0
