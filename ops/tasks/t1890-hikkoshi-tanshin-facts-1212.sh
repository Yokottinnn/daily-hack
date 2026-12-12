#!/bin/bash
# **単身引越しの公式の料金表・約款・一括見積もりの仕組み（t1890・読むだけ）。** 日通・ヤマト・佐川(SGH)・赤帽・アーク・引越し侍・ハコブ・国交省の公開ページを開いて本文を読む。料金に関するリンクは 1 階層だけ追う。ログインが要るページは開かない。LLM 不使用。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1890"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-hikkoshi-tanshin-facts-1212.md"
mkdir -p "$RDIR"
{ echo "# 単身引越しの一次情報（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.find-hikkoshi-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const TARGETS = [
  ['日通', 'https://www.nittsu.co.jp/hikkoshi/tanshin/', true],
  ['日通', 'https://www.nittsu.co.jp/hikkoshi/tanshin/price/', false],
  ['ヤマト', 'https://www.008008.jp/moving/', true],
  ['ヤマト', 'https://www.008008.jp/moving/single/', true],
  ['佐川', 'https://www2.sagawa-exp.co.jp/hikkoshi/', true],
  ['赤帽', 'https://www.akabou.or.jp/', false],
  ['アーク', 'https://www.ark-moving.com/', true],
  ['引越し侍', 'https://hikkoshizamurai.jp/', true],
  ['引越し侍', 'https://hikkoshizamurai.jp/guide/', false],
  ['ハコブ', 'https://hakobu.jp/', true],
  ['国交省', 'https://www.mlit.go.jp/notice/noticedata/sgml/1990/68227000/68227000.html', false],
  ['国交省', 'https://www.mlit.go.jp/jidosha/jidosha_tk4_000033.html', true],
];
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const t0 = Date.now();
const seen = new Set();
async function read(kind, url, follow, depth) {
  if (seen.has(url)) return; seen.add(url);
  console.log(`\n## ${kind}｜${url}`);
  if (Date.now() - t0 > 270000) { console.log('時間切れ'); return; }
  const pg = await ctx.newPage();
  let links = [];
  try {
    await pg.setViewportSize({ width: 1280, height: 900 }).catch(() => {});
    const r = await pg.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 });
    await pg.waitForTimeout(2500);
    const info = await pg.evaluate(() => {
      const t = (document.body.innerText || '').replace(/\n{3,}/g, '\n\n');
      const logos = [...document.querySelectorAll('img')].filter((i) => /logo|ロゴ/i.test((i.src || '') + (i.alt || '') + (i.className || ''))).slice(0, 3).map((i) => `${i.src}｜alt=${i.alt}｜${i.naturalWidth}x${i.naturalHeight}`);
      const ls = [...document.querySelectorAll('a[href]')].map((a) => [a.href, (a.textContent || '').trim().slice(0, 30)]).filter(([h, x]) => /料金|価格|price|fare|tariff|繁忙|プラン|約款|single|tanshin|ボックス/i.test(h + x));
      return { title: document.title, text: t.slice(0, 6000), logos, ls: ls.slice(0, 40) };
    });
    console.log(`HTTP ${r ? r.status() : '?'}｜最終 URL: ${pg.url()}｜題名: ${info.title}`);
    console.log(`ロゴ候補:\n${info.logos.map((x) => '- ' + x).join('\n') || '—'}`);
    console.log(`料金関連リンク:\n${info.ls.map((x) => '- ' + x.join('｜')).join('\n') || '—'}`);
    console.log('本文:\n```\n' + info.text + '\n```');
    links = info.ls;
  } catch (e) { console.log('エラー: ' + String(e).slice(0, 200)); }
  await pg.close().catch(() => {});
  await new Promise((r) => setTimeout(r, 1200));
  if (follow && depth === 0) {
    const host = new URL(url).host; let n = 0;
    for (const [h] of links) {
      if (n >= 2) break;
      try { const u = new URL(h); if (u.host !== host || seen.has(u.href) || /\.(pdf|jpg|png)$/i.test(u.pathname)) continue; n++; await read(kind + '(下層)', u.href, false, 1); } catch {}
    }
  }
}
for (const [k, u, f] of TARGETS) await read(k, u, f, 0);
process.exit(0);
JSEOF
run_limited() {
  local lim="$1"; shift
  "$@" &
  local pid=$! t0; t0=$(date +%s)
  while kill -0 "$pid" 2>/dev/null; do
    [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }
    sleep 2
  done
  wait "$pid" 2>/dev/null
}
run_limited 290 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
