#!/bin/bash
# x590（2026-12-05・読むだけ・LLM 不使用・$0）: x589 で、一覧の欄では 283 件が「フォロー中」ボタンで、うち 94 件は『フォローしていない』と覚えている人だった（ヘッダーの実数は 621 件）。一覧とプロフィールで食い違う人を開き直し、ボタンと鍵・ブロックなどの印を読む。
# 食い違う 8 件だけを開き直す（150 秒前後）。何も押さない。ハンドルは伏せる。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x590-read-following-cells.md"; PORT="${CDP_PORT:-18810}"; W="$HOME/.openclaw/workspace"; mkdir -p "$RDIR"
{ echo "# following の欄とヘッダーを読む（x590・\$0）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -n "$PWDIR" ] || { echo "⚠️ playwright-core が無い。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
VER="$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 100)"
[ -n "$VER" ] || { echo "⚠️ Chrome が CDP で応答しない。起動はしない。止まる" >> "$OUT"; cat "$OUT"; exit 0; }
run_limited() { local lim="$1"; shift; "$@" & local pid=$! t0; t0=$(date +%s); while kill -0 "$pid" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }; sleep 2; done; wait "$pid" 2>/dev/null; }
SCRIPT="$RDIR/.x590-render.js"
cat > "$SCRIPT" <<'JS'
const fs = require('fs');
const { chromium } = require(process.env.PW_DIR + '/playwright-core');
const NF = new Set((JSON.parse(fs.readFileSync(process.env.NF, 'utf8')) || []).map(x => String(x).toLowerCase()));
(async () => {
  const b = await chromium.connectOverCDP('http://127.0.0.1:' + process.env.CDP_PORT);
  const ctx = b.contexts()[0] || (await b.newContext());
  const p = await ctx.newPage();
  try {
    await p.goto('https://x.com/heng_ji31590/following', { waitUntil: 'domcontentloaded', timeout: 30000 }); await p.waitForTimeout(5000);
    const pick = [];
    for (let i = 0; i < 10 && pick.length < 8; i++) {
      const got = await p.evaluate(() => Array.from(document.querySelectorAll('[data-testid=UserCell]')).map(c => ({ h: (Array.from(c.querySelectorAll('a[href^="/"]')).map(x => x.getAttribute('href')).find(h => /^\/[^/?#]+$/.test(h)) || '').slice(1), t: (c.innerText || '').replace(/\n/g, ' ').slice(0, 120) })));
      for (const r of got) if (r.h && NF.has(r.h.toLowerCase()) && !pick.find(x => x.h === r.h)) pick.push(r);
      await p.mouse.wheel(0, 2600); await p.waitForTimeout(1100);
    }
    console.log('## 一覧で「フォロー中」と出ていて、フォローしていないと覚えている欄: ' + pick.length + ' 件を、プロフィールで開き直す（15 秒まで待つ・ハンドルは伏せる）\n');
    let n = 0;
    for (const r of pick) {
      n++;
      const q = await ctx.newPage();
      try {
        await q.goto('https://x.com/' + r.h, { waitUntil: 'domcontentloaded', timeout: 20000 });
        let info = null;
        for (let w = 0; w < 16; w++) {
          await q.waitForTimeout(1000);
          info = await q.evaluate(() => {
            const btns = Array.from(document.querySelectorAll('button,[role=button]')).map(x => (x.getAttribute('data-testid') || '?').replace(/^\d+/, 'ID') + ':' + (x.innerText || '').trim().slice(0, 10)).filter(x => /follow|cancel|pending|block/i.test(x));
            const t = (document.body && document.body.innerText) || '';
            return { btns, protectedAcc: /非公開|protected/i.test(t.slice(0, 600)), blocked: /ブロックされています|blocked you/i.test(t.slice(0, 600)), followsYou: /フォローされています|Follows you/i.test(t.slice(0, 600)), suspended: /凍結|suspended/i.test(t.slice(0, 600)), notfound: /存在しません|doesn.t exist/i.test(t.slice(0, 600)), len: t.length };
          });
          if (info.btns.some(x => /unfollow|cancel/i.test(x))) break;
        }
        console.log('- ' + n + '. 一覧の欄: [' + r.t.replace(/@[A-Za-z0-9_]+/g, '@<伏せ>').slice(0, 70) + '] → プロフィール: ' + JSON.stringify(info));
      } catch (e) { console.log('- ' + n + '. ⚠️ ' + String(e).slice(0, 100)); } finally { await q.close(); }
    }
  } catch (e) { console.log('⚠️ ' + String(e).slice(0, 200)); } finally { await p.close(); await b.close().catch(() => {}); }
})();
JS
RES="$RDIR/.x590-res.md"
PW_DIR="$PWDIR" CDP_PORT="$PORT" NF="$W/data/follow-balance-notfollowing.json" run_limited 230 node "$SCRIPT" > "$RES" 2>&1; RC=$?
echo "終了コード **$RC**" >> "$OUT"; echo >> "$OUT"
if [ -s "$RES" ]; then perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g' "$RES" >> "$OUT"; else echo "⚠️ 出力が空（$RC）" >> "$OUT"; fi
rm -f "$SCRIPT" "$RES"; echo >> "$OUT"; echo "LLM 不使用。**\$0/回**。" >> "$OUT"; head -c 300 "$OUT"; exit 0
