#!/bin/bash
# x588（2026-12-05・x587 の作り直し。x587 は node -e の引用が崩れて置き換え前に止まった）: 利用者「フォロー解除が効かない原因を直す」。費用 $0・LLM 不使用。
# 原因（x585・x586 で読んだ）: scrapeList が「フォロー中」の一覧のユーザー欄を全部拾い、おすすめ（まだフォローしていない人）も following に入る。
#   キャッシュは following 684 件（ヘッダーの実数は 581 前後）。12/5 の回は候補 16 件のうち 14 件が「実はフォローしていない」で押せなかった。
# 直し: /following の一覧では、ユーザー欄のうち「フォロー中（-unfollow）」ボタンがあるものだけを拾う。ボタンがまったく読めない（X の画面が変わった）ときは従来どおり全部拾う。
# 手順: バックアップ → 該当部分だけ置き換え（1 か所ずつ一致を確かめる）→ node --check → 一覧だけ集める（MODE=collect）を 1 回 → 前後の件数を出す。**解除はしない。**
set -uo pipefail
W="$HOME/.openclaw/workspace"; F="$W/scripts/follow-balance.js"; BAK="$W/scripts/follow-balance.js.bak-x588"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
OUT="${OPS_REPORT_DIR:-/tmp}/x588-fix-follow-balance-list.md"
LISTS="$W/data/follow-balance-lists.json"
hide() { perl -pe 's/@(?!heng_ji31590\b)[A-Za-z0-9_]{2,15}/@<伏せ>/g'; }
run_limited() { local lim="$1"; shift; "$@" & local pid=$! t0; t0=$(date +%s); while kill -0 "$pid" 2>/dev/null; do [ $(( $(date +%s) - t0 )) -ge "$lim" ] && { kill "$pid" 2>/dev/null; return 124; }; sleep 2; done; wait "$pid" 2>/dev/null; }
{
echo "# follow-balance の一覧の拾い方を直す（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo; echo "## 1. 直す前の一覧"; echo '```'
"$NODE_BIN" -e 'const j=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));console.log("at",j.at,"following",(j.following||[]).length,"followers",(j.followers||[]).length)' "$LISTS" 2>&1
echo '```'
echo; echo "## 2. 置き換え"; echo '```'
[ -f "$F" ] || { echo "follow-balance.js が無い。止まる"; echo '```'; exit 0; }
if grep -q 'x587: おすすめ' "$F"; then echo "もう直してある（x587）。置き換えない"; else
cp -p "$F" "$BAK" && echo "バックアップ: ${BAK#$HOME/}"
PATCH="$W/scripts/.x588-patch.js"
cat > "$PATCH" <<'PJS'
const fs = require("fs"); const p = process.argv[2]; const s = fs.readFileSync(p, "utf8");
const a = s.indexOf("async function scrapeList(page, url, want) {"); const b = s.indexOf("async function readProfile(");
if (a < 0 || b < 0 || b < a) { console.log("FAIL scrapeList の範囲が取れない"); process.exit(2); }
let f = s.slice(a, b); const cnt = (x, y) => x.split(y).length - 1;
const R = [
  [String.raw`async function scrapeList(page, url, want) {`, String.raw`async function scrapeList(page, url, want, onlyFollowing) {   // x587: onlyFollowing=true なら「フォロー中」ボタンがある欄だけ拾う`],
  [String.raw`const got = await page.evaluate(() => {`, String.raw`const got = await page.evaluate((onlyF) => {`],
  [String.raw`const all = Array.from(document.querySelectorAll("[data-testid=UserCell] a[href^=\"/\"]"));`,
   String.raw`// x587: おすすめ（まだフォローしていない人）が一覧に混ざる。フォロー中ボタン（-unfollow）がある欄だけ拾う。ボタンが 1 つも読めなければ従来どおり全部拾う
      const cellsAll = Array.from(document.querySelectorAll("[data-testid=UserCell]"));
      const withBtn = cellsAll.filter((c) => c.querySelector('[data-testid$="-follow"],[data-testid$="-unfollow"]'));
      const useF = onlyF && withBtn.length > 0;
      const cellsUse = useF ? cellsAll.filter((c) => c.querySelector('[data-testid$="-unfollow"]')) : cellsAll;
      const all = [];
      for (const c of cellsUse) for (const el of Array.from(c.querySelectorAll("a[href^=\"/\"]"))) all.push(el);`],
  ["      return out;\n    });", "      return out;\n    }, !!onlyFollowing);"]
];
for (const [x, y] of R) { const n = cnt(f, x); if (n !== 1) { console.log("FAIL 一致が " + n + " 件: " + x.slice(0, 60)); process.exit(3); } f = f.replace(x, () => y); }
let t = s.slice(0, a) + f + s.slice(b);
const call = 'scrapeList(page, "https://x.com/" + me + "/following", 800)';
if (cnt(t, call) !== 1) { console.log("FAIL 呼び出しの一致が " + cnt(t, call) + " 件"); process.exit(4); }
t = t.replace(call, () => 'scrapeList(page, "https://x.com/" + me + "/following", 800, true)');
fs.writeFileSync(p + ".x587tmp", t); console.log("OK 置き換えを書いた（一時ファイル）");
PJS
"$NODE_BIN" "$PATCH" "$F" 2>&1
RC=$?
if [ "$RC" -ne 0 ]; then echo "置き換えに失敗（$RC）。元のまま。止まる"; echo '```'; exit 0; fi
cp "$F.x587tmp" "$W/scripts/.x587-check.js" && "$NODE_BIN" --check "$W/scripts/.x587-check.js" 2>&1 | head -5
CRC=${PIPESTATUS[0]}; rm -f "$W/scripts/.x587-check.js"
if [ "$CRC" -ne 0 ]; then echo "構文エラー。元のまま。止まる"; rm -f "$F.x587tmp"; echo '```'; exit 0; fi
mv "$F.x587tmp" "$F" && echo "置き換えた（構文 OK）"
fi
echo '```'
echo; echo "## 3. 一覧だけ集める（MODE=collect・解除はしない・235 秒で打ち切り）"; echo '```'
LOGF="$W/logs/x587-collect.log"
( cd "$W" && run_limited 235 env MODE=collect "$NODE_BIN" "$F" > "$LOGF" 2>&1 ); echo "終了 rc=$?"
tail -n 14 "$LOGF" | cut -c1-200 | hide
echo '```'
echo; echo "## 4. 直したあとの一覧"; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const j=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
console.log("at",j.at,"following",(j.following||[]).length,"followers",(j.followers||[]).length);
const nf=new Set(JSON.parse(fs.readFileSync(process.argv[2],"utf8")).map(x=>String(x).toLowerCase()));
console.log("following のうち、フォローしていないと覚えている数:",(j.following||[]).filter(x=>nf.has(String(x).toLowerCase())).length);
' "$LISTS" "$W/data/follow-balance-notfollowing.json" 2>&1
echo '```'
echo; echo "## 戻すとき"; echo '```bash'; echo "cp -p \"$BAK\" \"$F\""; echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
