#!/bin/bash
# x678（2026-12-12・読むだけ・$0）: x677 で、新しい X は data-testid が消え、article も role="none" だと分かった。フォロー・解除・返信の部品を直すために、実際の構造を深く読む。① フォロー中の一覧の 1 行（ユーザーのリンクから親をたどって、フォロー中のボタンを含む行）② タイムラインの最初の投稿 1 本全体（本文・時刻・いいね・返信・リポストのボタン）③ 認証済みフォロワーの一覧の 1 行。クラス名は落とす。他人のハンドルは伏せる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x678-read-new-x-rows.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
echo "# 新しい X の行の作り（$(date '+%F %T') JST・読むだけ・\$0）" > "$OUT"; echo >> "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -z "$PWDIR" ] || [ -z "$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 20)" ] && { echo "playwright-core か Chrome(CDP) が無い" >> "$OUT"; head -c 200 "$OUT"; exit 0; }
S="$RDIR/.x678.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const strip = (h) => h.replace(/\sclass="[^"]*"/g, '').replace(/\sstyle="[^"]*"/g, '').replace(/\ssrcset="[^"]*"/g, '').replace(/\ssrc="[^"]*"/g, ' src=…').replace(/<svg[\s\S]*?<\/svg>/g, '<svg/>').replace(/@[A-Za-z0-9_]{2,15}/g, '@<伏せ>').replace(/href="\/(?!status)[A-Za-z0-9_]{1,15}(\/[a-z_]+)?"/g, 'href="/<handle>$1"').replace(/\s+/g, ' ');
const run = async (name, u, fn) => {
  console.log('## ' + name + '\n' + u);
  const p = await ctx.newPage();
  try { await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 }); await p.waitForTimeout(7500);
    const r = await p.evaluate(fn); console.log('```html\n' + strip(r || '（取れず）').slice(0, 6500) + '\n```\n');
  } catch (e) { console.log('取れない: ' + String(e).slice(0, 120) + '\n'); } finally { await p.close().catch(() => {}); }
};
const rowOf = () => { // ユーザーへのリンクから親をたどり、ボタン（フォロー中・フォローする 等）を含む最小の行
  const main = document.querySelector('main') || document.body;
  const btnRe = /フォロー中|フォローする|フォローバック|Following|Follow/;
  const links = Array.from(main.querySelectorAll('a[href^="/"]')).filter(a => /^\/[A-Za-z0-9_]{1,15}$/.test(a.getAttribute('href') || '') && a.getAttribute('href') !== '/home');
  for (const a of links.slice(0, 40)) { let e = a; for (let i = 0; i < 9 && e; i++) { e = e.parentElement; if (!e) break; const bs = Array.from(e.querySelectorAll('button,[role=button]')); if (bs.some(x => btnRe.test((x.innerText || '') + (x.getAttribute('aria-label') || '')))) return e.outerHTML; } }
  return null;
};
const post = () => { const a = document.querySelector('article'); return a ? a.outerHTML : null; };
await run('フォロー中の一覧の 1 行', 'https://x.com/heng_ji31590/following', rowOf);
await run('認証済みフォロワーの一覧の 1 行', 'https://x.com/heng_ji31590/verified_followers', rowOf);
await run('タイムラインの最初の投稿 1 本（全体）', 'https://x.com/home', post);
await b.close().catch(() => {});
JS
( PW_DIR="$PWDIR" CDP_PORT="$PORT" "$NODE_BIN" "$S" >> "$OUT" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 150 ] && { kill "$PID" 2>/dev/null; echo "150 秒で打ち切り" >> "$OUT"; break; }; sleep 2; done )
rm -f "$S"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
