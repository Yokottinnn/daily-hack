#!/bin/bash
# x681（2026-12-12）: 新しい X の画面に、旧 testid を後付けする仕組みを Mac に入れる（フォロー・解除・返信・読み取りの 125 本のスクリプトを書き換えずに動かす）。
# ① 目印の文（ops/data/x-testid-shim.js）を workspace/lib/ に置く ② workspace の playwright-core（1.55.1）の BrowserContext.newPage を、新しいページに目印の文を差し込む形に変える（バックアップ付き・構文を確かめ、駄目なら元に戻す）③ 読むだけの確認（フォロー中の一覧・ホームで、旧 testid が付いて見えるか数える。何も押さない）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x681-install-x-testid-shim.md"; mkdir -p "$RDIR" "$W/lib"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
echo "# 旧 testid の後付けを入れる（$(date '+%F %T') JST）" > "$OUT"; echo >> "$OUT"
git -C "$REPO" fetch -q origin main 2>/dev/null || true
git -C "$REPO" show origin/main:ops/data/x-testid-shim.js > "$W/lib/x-testid-shim.js.new" 2>/dev/null
echo "## ① 目印の文" >> "$OUT"; echo '```' >> "$OUT"
cp "$W/lib/x-testid-shim.js.new" "$RDIR/.x681-shim-check.js"
if [ -s "$W/lib/x-testid-shim.js.new" ] && "$NODE_BIN" --check "$RDIR/.x681-shim-check.js" >> "$OUT" 2>&1; then mv "$W/lib/x-testid-shim.js.new" "$W/lib/x-testid-shim.js"; echo "置いた: $W/lib/x-testid-shim.js ($(wc -c < "$W/lib/x-testid-shim.js" | tr -d ' ') bytes)" >> "$OUT"; else echo "目印の文が取れない・構文エラー。止まる" >> "$OUT"; echo '```' >> "$OUT"; head -c 300 "$OUT"; exit 0; fi
rm -f "$RDIR/.x681-shim-check.js"; echo '```' >> "$OUT"
echo >> "$OUT"; echo "## ② playwright-core の newPage" >> "$OUT"; echo '```' >> "$OUT"
BC="$W/node_modules/playwright-core/lib/client/browserContext.js"
"$NODE_BIN" -e '
const fs=require("fs");const p=process.argv[1];let s=fs.readFileSync(p,"utf8");
if(s.includes("x681-shim")){console.log("もう入っている");process.exit(0);}
fs.writeFileSync(p+".bak-x681",s);
const A="return import_page.Page.from((await this._channel.newPage()).page);";
if(!s.includes(A)){console.log("newPage の行が見つからない（版が違う）。何も変えない");process.exit(0);}
const B="{ const __xp = import_page.Page.from((await this._channel.newPage()).page); /* x681-shim */ try { const __xs = require(\"fs\").readFileSync(require(\"os\").homedir() + \"/.openclaw/workspace/lib/x-testid-shim.js\", \"utf8\"); await __xp.addInitScript(__xs); } catch (_) {} return __xp; }";
s=s.replace(A,B);fs.writeFileSync(p,s);console.log("newPage を書き換えた");' "$BC" >> "$OUT" 2>&1
cp "$BC" "$RDIR/.x681-bc-check.js"
if "$NODE_BIN" --check "$RDIR/.x681-bc-check.js" >> "$OUT" 2>&1; then echo "構文 OK" >> "$OUT"; else echo "構文エラー → 元に戻す" >> "$OUT"; [ -f "$BC.bak-x681" ] && cp "$BC.bak-x681" "$BC"; fi
rm -f "$RDIR/.x681-bc-check.js"
( cd "$W" && "$NODE_BIN" -e 'require("playwright-core");console.log("require 成功")' ) >> "$OUT" 2>&1
echo '```' >> "$OUT"
echo >> "$OUT"; echo "## ③ 確認（読むだけ・何も押さない）" >> "$OUT"; echo '```' >> "$OUT"
S="$RDIR/.x681-verify.cjs"
cat > "$S" <<'JS'
const { chromium } = require(process.env.W + '/node_modules/playwright-core');
(async () => {
  const b = await chromium.connectOverCDP('http://127.0.0.1:' + process.env.CDP_PORT);
  const ctx = b.contexts()[0];
  for (const [name, u] of [['フォロー中の一覧', 'https://x.com/heng_ji31590/following'], ['ホーム', 'https://x.com/home']]) {
    const p = await ctx.newPage();
    try { await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(7000);
      const r = await p.evaluate(() => { const q = (s) => document.querySelectorAll(s).length; return { UserCell: q('[data-testid="UserCell"]'), unfollowBtn: q('[data-testid$="-unfollow"]'), followBtn: q('[data-testid$="-follow"]'), tweet: q('article[data-testid="tweet"]'), tweetText: q('[data-testid="tweetText"]'), userName: q('[data-testid="User-Name"]'), like: q('[data-testid="like"]'), unlike: q('[data-testid="unlike"]'), reply: q('[data-testid="reply"]'), shim: !!window.__xshim }; });
      console.log(name + ' ' + JSON.stringify(r));
    } catch (e) { console.log(name + ' 取れない ' + String(e).slice(0, 100)); } finally { await p.close().catch(() => {}); }
  }
  await b.close().catch(() => {});
})();
JS
( W="$W" CDP_PORT="$PORT" "$NODE_BIN" "$S" >> "$OUT" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 100 ] && { kill "$PID" 2>/dev/null; echo "100 秒で打ち切り" >> "$OUT"; break; }; sleep 2; done )
rm -f "$S"; echo '```' >> "$OUT"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"
head -c 600 "$OUT"; exit 0
