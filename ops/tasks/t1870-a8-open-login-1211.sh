#!/bin/bash
# **自動化用 Chrome に A8 のログイン画面を開いて、そのまま残す（t1870・読むだけ・買わない・認証は突破しない）。** 利用者がその窓で ID・パスワードと二段階認証・画像認証を通し、「このブラウザを信頼する」にチェックを入れるため。
# 2026-12-11 利用者「ろぐいんはしたけど自動化用のやつではやってない」→「Mac にログイン画面を開かせて、そこで通す」を選んだ。asp-sync（毎朝 6:12）が使う Chrome の窓に A8 の Cookie が付かないと、毎朝止まる。
# やること: CDP の Chrome に新しいタブで提携中プログラム一覧を開く → 前面に出す → **閉じずに残す**。ID・パスワードは入力しない（利用者が入れる）。本文は保存しない。
# ## 費用（最上位ルール 2-B）: LLM 不使用。**1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1870"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-a8-open-login-1211.md"
PORT="${CDP_PORT:-18810}"
mkdir -p "$RDIR"
{ echo "# A8 のログイン画面を自動化用 Chrome で開く（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
VER="$(curl -sS --max-time 5 "http://127.0.0.1:$PORT/json/version" 2>/dev/null | head -c 400)"
if [ -z "$VER" ]; then echo "- ⚠️ Chrome が CDP（$PORT）で応答しない。新しく起動はしない" >> "$OUT"; cat "$OUT"; exit 0; fi
echo "- Chrome: CDP $PORT で応答あり" >> "$OUT"
echo "- /json/version: \`$(echo "$VER" | tr '\n' ' ' | head -c 300)\`" >> "$OUT"
JS="$RDIR/.a8-open-$TID.mjs"
cat > "$JS" <<'JSEOF'
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')].find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
console.log(`- 既存のタブ: ${ctx.pages().length} 枚`);
const pg = await ctx.newPage();
try {
  await pg.goto('https://pub.a8.net/a8v2/media/partnerProgramListAction.do', { waitUntil: 'domcontentloaded', timeout: 30000 });
  await pg.waitForTimeout(3000);
  await pg.bringToFront().catch(() => {});
  const t = await pg.title();
  const url = pg.url();
  const form = await pg.evaluate(() => ({ pass: !!document.querySelector('input[type=password]'), trust: !!document.querySelector('#a8-trust-device, input[name=a8_trust_device]'), human: /認証コード|ワンタイム|確認コード|二段階|2段階|reCAPTCHA|画像認証|私はロボットではありません/.test(document.body.innerText || '') }));
  console.log(`- 開いたタブ: 題名「${t}」／住所 ${url.slice(0, 90)}`);
  console.log(`- 画面: パスワード欄 ${form.pass}／「信頼する」のチェック ${form.trust}／認証の文言 ${form.human}`);
  console.log(/auth\.a8\.net|login/i.test(url) ? '- 状態: **ログイン画面で待っている**（利用者が通す）' : '- 状態: **ログイン済みの画面が開いた**（認証は不要）');
} catch (e) { console.log('- ⚠️ ' + String(e).slice(0, 160)); }
// タブは閉じない。接続だけ切る
process.exit(0);
JSEOF
CDP_PORT="$PORT" "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
