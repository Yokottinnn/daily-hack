#!/bin/bash
# **新豊洲のクリスマスマーケット入場無料の投稿をもう 1 回だけ出し直す（x569）。x568 は画像の説明（ALT）を入れる画面で 1 枚目を見つけられず、投稿の前で止まった（出ていない）。**
# 利用者（2026-12-03 チャット）:「非常に細かい修正であとも確認する必要ないので、リンクを追加してくれたら、後はもうこの後すぐ投稿していいよ／すぐにとうこうして」。
POST_APPROVAL_QUOTE="非常に細かい修正であとも確認する必要ないので、リンクを追加してくれたら、後はもうこの後すぐ投稿していいよ すぐにとうこうして"
POST_APPROVAL_AT="2026-12-03 21:1x JST（チャット）"
POST_SET_KEY="news-shintoyosu-xmas-free"
# 出ていないことをキューで確かめてから 1 回だけ走らせる。出ていたら何もしない。LLM を呼ばない（$0）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; S="$W/scripts"
ID="x-news-20261203-shintoyosu-xmas-free"; ALTF="$D/.x568-shintoyosu-xmas-free-alts.json"
WB="$S/.publish-shintoyosu-xmas-free-writeback.js"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x569-retry-shintoyosu-xmas-free.md"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(xox[abp]-|sk-ant-|sk-)[A-Za-z0-9_-]{6,}/<伏せ>/g; s/(auth_token=|ct0=)[A-Za-z0-9]+/$1<伏せ>/g'; }
{
echo "# 新豊洲の入場無料を出し直す（$(date '+%Y-%m-%d %H:%M:%S') JST・\$0）"
echo; echo "## 0. キューの状態"; echo '```'
ST="$("$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);const e=rows.find(x=>x&&x.id===process.argv[2]);console.log(e?(e.x_tweet_id?"posted "+e.x_tweet_id:"notposted "+e.status):"none")' "$D/post_queue.json" "$ID" 2>&1)"
echo "  $ST"; ls -l "$ALTF" "$WB" 2>&1 | sed 's/^/  /'
echo '```'
case "$ST" in posted*) echo "- **もう出ている。何もしない。**"; exit 0;; none) echo "- **キューに無い。止まる。**"; exit 1;; esac
echo; echo "## 1. 出す"; echo '```'
cd "$W" || exit 1
OUTP="$(ALT_TEXTS_FILE="$ALTF" /bin/bash "$S/run-publish.sh" "$ID" 2>&1)"; RC=$?
printf '%s\n' "$OUTP" | tail -n 15 | cut -c1-400
printf '%s' "$OUTP" | "$NODE_BIN" "$WB" "$D/post_queue.json" "$ID" 2>&1
echo "  rc=$RC"
echo '```'
echo; echo "**LLM を呼んでいない（\$0）。**"
} 2>&1 | clean > "$OUT"
grep -q "t1=[0-9]" "$OUT" && echo "出た / $(basename "$OUT")" || echo "**出ていない。レポートを見ること** / $(basename "$OUT")"
exit 0
