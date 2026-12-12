#!/bin/bash
# x677（2026-12-12・読むだけ・$0）: 12/10 以降、フォロー中の一覧が 0 件・フォロワーの取得が 0 件・コメント候補なし・verified_followers の待ちがタイムアウト、となっている（x674）。X の画面が新しい作り（data-testid が無い）に変わったとみて、実際の DOM（一覧のユーザー行・タイムラインの投稿・プロフィールの数字）の作りを読む。クラス名は落として構造だけ。他人のハンドルは伏せる。何も押さない。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; PORT="${CDP_PORT:-18810}"
OUT="$RDIR/x677-read-new-x-dom.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
echo "# 新しい X の DOM（$(date '+%F %T') JST・読むだけ・\$0）" > "$OUT"; echo >> "$OUT"
PWDIR=""; for d in "$W/node_modules" "$HOME/openclaw/node_modules"; do [ -d "$d/playwright-core" ] && { PWDIR="$d"; break; }; done
[ -z "$PWDIR" ] || [ -z "$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 20)" ] && { echo "playwright-core か Chrome(CDP) が無い" >> "$OUT"; head -c 200 "$OUT"; exit 0; }
S="$RDIR/.x677.mjs"
cat > "$S" <<'JS'
import { createRequire } from 'node:module';
const req = createRequire(process.env.PW_DIR + '/x.js');
const { chromium } = req('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT}`);
const ctx = b.contexts()[0];
const strip = (h) => h.replace(/\sclass="[^"]*"/g, '').replace(/\sstyle="[^"]*"/g, '').replace(/@[A-Za-z0-9_]{2,15}/g, '@<伏せ>').replace(/\s+/g, ' ');
const pages = [
  ['フォロー中の一覧', 'https://x.com/heng_ji31590/following'],
  ['ホーム（タイムライン）', 'https://x.com/home'],
  ['プロフィール（数字）', 'https://x.com/heng_ji31590'],
];
for (const [name, u] of pages) {
  console.log('## ' + name + '\n' + u);
  const p = await ctx.newPage();
  try {
    await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await p.waitForTimeout(7000);
    const r = await p.evaluate(() => {
      const tids = {}; document.querySelectorAll('[data-testid]').forEach(e => { const t = e.getAttribute('data-testid'); tids[t] = (tids[t] || 0) + 1; });
      const slots = {}; document.querySelectorAll('[data-slot]').forEach(e => { const t = e.getAttribute('data-slot'); slots[t] = (slots[t] || 0) + 1; });
      const art = document.querySelectorAll('article').length;
      const cells = document.querySelectorAll('[data-testid="UserCell"]').length;
      const main = document.querySelector('main') || document.body;
      const first = (sel) => { const e = main.querySelector(sel); return e ? e.outerHTML.slice(0, 2600) : null; };
      return { url: location.pathname, title: document.title.slice(0, 40), tidKinds: Object.keys(tids).length, tids: Object.entries(tids).slice(0, 25), slots: Object.entries(slots).slice(0, 25), article: art, userCell: cells,
        firstArticle: first('article'), firstUserLink: (() => { const a = Array.from(main.querySelectorAll('a[href^="/"]')).filter(x => /^\/[A-Za-z0-9_]{1,15}$/.test(x.getAttribute('href') || '')).slice(0, 3).map(x => x.outerHTML.slice(0, 300)); return a; })(),
        headerNums: Array.from(main.querySelectorAll('a[href$="/verified_followers"],a[href$="/followers"],a[href$="/following"]')).slice(0, 4).map(x => x.outerHTML.slice(0, 400)) };
    });
    console.log('url=' + r.url + ' ／ title=' + r.title + ' ／ testid の種類=' + r.tidKinds + ' ／ article=' + r.article + ' ／ UserCell=' + r.userCell);
    console.log('testid: ' + JSON.stringify(r.tids));
    console.log('data-slot: ' + JSON.stringify(r.slots));
    console.log('```html');
    if (r.firstArticle) console.log('[最初の article]\n' + strip(r.firstArticle));
    console.log('[ユーザーへのリンク（先頭）]\n' + strip((r.firstUserLink || []).join('\n')));
    console.log('[数字のリンク]\n' + strip((r.headerNums || []).join('\n')));
    console.log('```\n');
  } catch (e) { console.log('取れない: ' + String(e).slice(0, 120) + '\n'); } finally { await p.close().catch(() => {}); }
}
await b.close().catch(() => {});
JS
( PW_DIR="$PWDIR" CDP_PORT="$PORT" "$NODE_BIN" "$S" >> "$OUT" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 150 ] && { kill "$PID" 2>/dev/null; echo "150 秒で打ち切り" >> "$OUT"; break; }; sleep 2; done )
rm -f "$S"; echo "何も押していない。LLM 不使用・\$0。" >> "$OUT"; head -c 300 "$OUT"; exit 0
