#!/bin/bash
# **クリスマスマーケット 8 会場を 1 回だけ出し直す（x574）。x571 は 12/4 11:53 と 11:54 の 2 回とも、投稿画面の入力欄が 30 秒出ずに止まった（出ていない・x573）。**
# 利用者（2026-12-03 21:4x JST ダイアログの自由記入）:「12月4日金曜日に投稿して」。同じ日のうちに出し直す。
POST_APPROVAL_QUOTE="12月4日金曜日に投稿して"
POST_APPROVAL_AT="2026-12-03 21:4x JST（ダイアログの自由記入）"
POST_SET_KEY="blog-xmas-market-hikaku"
# 先に投稿画面を開いて入力欄が出るかを見て、画面を撮る（ログインの切れ・別の画面が被さっていないか）。出るなら出す。出ないなら出さずに止まる。LLM 不使用（$0）。
set -uo pipefail
W="$HOME/.openclaw/workspace"; D="$W/data"; S="$W/scripts"
ID="x-blog-20261204-xmas-market-hikaku"; ALTF="$D/.x571-xmas-market-hikaku-alts.json"
WB="$S/.publish-xmas-market-hikaku2-writeback.js"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x574-retry-xmas-market.md"; mkdir -p "$RDIR/x574"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s/(auth_token=|ct0=)[A-Za-z0-9]+/$1<伏せ>/g'; }
{
echo "# 8 会場を出し直す（$(date '+%Y-%m-%d %H:%M:%S') JST・\$0）"
echo; echo "## 0. キュー"; echo '```'
ST="$("$NODE_BIN" -e 'const q=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));const rows=Array.isArray(q)?q:(q.queue||q.items||q.posts);const e=rows.find(x=>x&&x.id===process.argv[2]);console.log(e?(e.x_tweet_id?"posted "+e.x_tweet_id:"notposted "+e.status):"none")' "$D/post_queue.json" "$ID" 2>&1)"
echo "  $ST"; echo '```'
case "$ST" in posted*) echo "- もう出ている。何もしない"; exit 0;; none) echo "- キューに無い。止まる"; exit 1;; esac
echo; echo "## 1. 投稿画面を開いて見る"; echo '```'
cat > "$RDIR/.x574-probe.mjs" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.W + '/node_modules/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP('http://127.0.0.1:18810');
const ctx = b.contexts()[0]; const p = await ctx.newPage();
try {
  await p.goto('https://x.com/compose/post', { waitUntil: 'domcontentloaded', timeout: 30000 });
  let ok = false; try { await p.waitForSelector('div[data-testid^="tweetTextarea_"][contenteditable="true"]', { timeout: 20000 }); ok = true; } catch (_) {}
  console.log('url=' + p.url()); console.log('textarea=' + ok);
  const t = await p.evaluate(() => (document.body.innerText || '').slice(0, 300).replace(/\s+/g, ' ')); console.log('見えている文字（先頭）: ' + t);
  await p.screenshot({ path: process.env.SHOT });
} catch (e) { console.log('ERR ' + String(e.message).slice(0, 200)); }
await p.close(); process.exit(0);
JS
W="$W" SHOT="$RDIR/x574/compose.png" "$NODE_BIN" "$RDIR/.x574-probe.mjs" 2>&1 | cut -c1-400
echo '```'
if ! grep -q "textarea=true" "$OUT" 2>/dev/null; then :; fi
} 2>&1 | clean > "$OUT"
if grep -q "textarea=true" "$OUT"; then
{
echo; echo "## 2. 出す"; echo '```'
cd "$W" || exit 1
OUTP="$(ALT_TEXTS_FILE="$ALTF" /bin/bash "$S/run-publish.sh" "$ID" 2>&1)"; RC=$?
printf '%s\n' "$OUTP" | tail -n 15 | cut -c1-400
printf '%s' "$OUTP" | "$NODE_BIN" "$WB" "$D/post_queue.json" "$ID" 2>&1
echo "  rc=$RC"; echo '```'
} 2>&1 | clean >> "$OUT"
else
echo "- **入力欄が出ない。出さずに止めた。画面は x574/compose.png**" >> "$OUT"
fi
echo "**LLM 不使用（\$0）。**" >> "$OUT"
grep -q "t1=[0-9]" "$OUT" && echo "出た" || echo "**出ていない。レポートを見ること**"
exit 0
