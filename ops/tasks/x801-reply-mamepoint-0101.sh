#!/bin/bash
# x801（2027-01-01・$0）: 利用者が指した、こちらのあけおめ投稿への返信（2138835700766355578）へ、いいねと返信を 1 件ずつ。返信は確認なしで出してよい決まり（2026-11-11）。文面は tone-gate（reply-tone-check）を通した（block・warn とも無し）。他人のハンドルは伏せる。
POST_APPROVAL_QUOTE="これにいいねと返信しておいてね"
POST_APPROVAL_AT="2027-01-01 JST（チャット）"
POST_SET_KEY="reply-mamepoint-0101"
set -uo pipefail
W="$HOME/.openclaw/workspace"; RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x801-reply-mamepoint-0101.md"; mkdir -p "$RDIR"
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
TARGET="https://x.com/mamepoint/status/2138835700766355578"
clean() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g; s#x\.com/mamepoint/#x.com/<伏せ>/#g'; }
{ echo "# 返信を出す（$(date '+%F %T') JST・\$0）"; echo '```'
git -C "$REPO" fetch -q origin main 2>/dev/null
TXT="$(git -C "$REPO" show origin/main:scripts/image-review/posts.json | "$NODE_BIN" -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const t=JSON.parse(s)["reply-mamepoint-0101"];process.stdout.write(Array.isArray(t)&&t[0]?t[0]:"")})')"
case "$TXT" in *"ついてきてくれて"*) echo "文面: $TXT（${#TXT} 文字）";; *) echo "文面が取れない・版が違う。出さない"; echo '```'; exit 0;; esac
cd "$W" || exit 0
PC="scripts/post-comment.js"
R="$("$NODE_BIN" "$PC" "$(printf '%s' "$TXT" | base64)" "$TARGET" "null" 2>&1)"; RC=$?
printf '%s\n' "$R" | tail -3 | cut -c1-400 | clean
echo "rc=$RC"
echo '```'; echo; echo "**返信 1 件だけ。LLM 不使用（\$0）。**"
} > "$OUT" 2>&1

# いいね（返信のあとに 1 回だけ。CDP で対象の記事の like ボタンを押す）
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
if [ -n "$PWDIR" ]; then
cat > "$RDIR/.x801.mjs" <<'JS'
import { createRequire } from 'node:module';
const { chromium } = createRequire(process.env.PW_DIR + '/x.js')('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || 18810}`);
const p = await b.contexts()[0].newPage();
try {
  await p.goto('https://x.com/i/status/2138835700766355578', { waitUntil: 'domcontentloaded', timeout: 25000 });
  await p.waitForSelector('article', { timeout: 30000 }); await p.waitForTimeout(4000);
  const idx = await p.evaluate(() => [...document.querySelectorAll('article')].findIndex(a => /まめポン/.test(a.innerText)));
  if (idx < 0) console.log('like: 対象の記事が見つからない。押さない');
  else {
    const a = p.locator('article').nth(idx);
    if (await a.locator('[data-testid="unlike"]').count()) console.log('like: もう押してある');
    else { await a.locator('[data-testid="like"]').click(); await p.waitForTimeout(2000); console.log('like: 押した → ' + ((await a.locator('[data-testid="unlike"]').count()) ? '確認 OK' : '確認できず')); }
  }
} catch (e) { console.log('like: 失敗 ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
process.exit(0);
JS
PW_DIR="$PWDIR" CDP_PORT="${CDP_PORT:-18810}" "$NODE_BIN" "$RDIR/.x801.mjs" 2>&1 | tail -2 >> "$OUT"
fi
grep -E '文面|rc=|ok|like' "$OUT" | head -4 | clean
exit 0
