#!/bin/bash
# x654（2026-12-11/12）: X の新しい投稿画面（textarea 型・testid なし）に post-via-playwright.js と post-comment.js を合わせる。新旧どちらの画面でも動く（利用者がダイアログで選んだ）。
# やること: ① 元ファイルをバックアップ ② 入力欄の selector を新旧の和集合に ③ ページに「ポスト」「返信」ボタンと添付枠へ旧 testid の目印を付ける初期スクリプトを足す ④ 画像の添付を「メディアを追加」のファイル選択経由に ⑤ ALT の入れ方を新しい画面（編集ボタン→詳細→保存）に ⑥ X_DRYRUN=1 のとき送信前で止める ⑦ 構文を確かめ、駄目なら元に戻す ⑧ 2 枚＋ALT で DRYRUN（投稿しない）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="$RDIR/x654-patch-new-composer.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
PATCH="$RDIR/.x654-patch.cjs"
cat > "$PATCH" <<'JS'
const fs = require("fs");
const log = [];
const SEL_OLD = `'div[data-testid^="tweetTextarea_"][contenteditable="true"]'`;
const SEL_NEW = `'div[data-testid^="tweetTextarea_"][contenteditable="true"], [role="dialog"] textarea[aria-label^="いまどうしてる"], textarea[aria-label^="返信をポスト"]'`;
const INIT = `await page.addInitScript(() => { /* x654: 新しい投稿画面（testid なし）に旧 testid の目印を付ける */
      const __xtag = () => { try {
        const tag = (el, v) => { if (el && !el.getAttribute("data-testid")) el.setAttribute("data-testid", v); };
        const sync = (b) => { if (b) b.setAttribute("aria-disabled", (b.disabled || b.getAttribute("aria-disabled") === "true") ? "true" : "false"); };
        document.querySelectorAll('[role="dialog"] button').forEach((b) => { if ((b.innerText || "").trim() === "ポスト") { tag(b, "tweetButton"); sync(b); } });
        document.querySelectorAll('[role="dialog"] [data-slot="xds-modal-body"]').forEach((e) => tag(e, "attachments"));
        const ta = document.querySelector('textarea[aria-label^="返信をポスト"]');
        if (ta) { let a = ta; for (let k = 0; k < 8 && a; k++) { a = a.parentElement; const b = a && Array.from(a.querySelectorAll("button")).find((x) => (x.innerText || "").trim() === "返信"); if (b) { tag(b, "tweetButtonInline"); sync(b); break; } } }
      } catch (_) {} };
      setInterval(__xtag, 400);
    });
    `;
const ALT_NEW = `if (process.env.ALT_TEXTS_FILE) {
        step = "alt-text";
        const alts = JSON.parse(fs.readFileSync(process.env.ALT_TEXTS_FILE, "utf8"));
        for (let i = 0; i < alts.length; i++) {
          if (!alts[i]) continue;
          // x654: 新しい投稿画面。添付ごとの「<ファイル名>を編集」→ 編集画面（最後のダイアログ）の「詳細」→「保存」
          const fname = String(imagePaths[i] || "").split("/").pop();
          let opened = false;
          const eb = page.locator('[role="dialog"] button[aria-label="' + fname + 'を編集"]').first();
          if (await eb.count()) { await eb.click(); opened = true; }
          else { const wr = page.locator('[role="dialog"] button[aria-label="説明を追加"]').first(); if (await wr.count() && i === 0) { await wr.click(); opened = true; } }
          if (!opened) throw new Error("ALT の入口が見つからない（" + (i + 1) + " 枚目・" + fname + "）");
          await page.waitForTimeout(2500);
          const ed = page.locator('[role="dialog"]').last();
          let box = ed.locator("textarea").first();
          if (!(await box.count())) {
            await ed.locator('button[aria-label="画像の説明を編集"]').first().click().catch(() => {});
            await page.waitForTimeout(1500);
            box = ed.locator("textarea").first();
          }
          if (!(await box.count())) throw new Error("ALT の入力欄が見つからない（" + (i + 1) + " 枚目）");
          await box.fill(alts[i]);
          await page.waitForTimeout(500);
          const got = await box.inputValue();
          if (got.replace(/\\s/g, "") !== String(alts[i]).replace(/\\s/g, "")) throw new Error("ALT が入りきらない（" + (i + 1) + " 枚目） got_len=" + got.length + " want_len=" + alts[i].length);
          const save = ed.locator('button:has-text("保存")').first();
          if (!(await save.count())) throw new Error("ALT の保存ボタンが無い");
          await save.click();
          await page.waitForTimeout(1800);
          console.error("[post-via-playwright] alt set for image " + (i + 1) + " (" + got.length + " chars)");
        }
      }`;
const ATTACH_OLD = `await fileInput.setInputFiles(imagePaths.length > 1 ? imagePaths : imagePaths[0]);`;
const ATTACH_NEW = `{ const __add = page.locator('[role="dialog"] button[aria-label="メディアを追加"]').first(); let __done = false;
        if (await __add.count()) { const [__fc] = await Promise.all([page.waitForEvent("filechooser", { timeout: 8000 }).catch(() => null), __add.click().catch(() => {})]); if (__fc) { await __fc.setFiles(imagePaths); __done = true; } }
        if (!__done) await fileInput.setInputFiles(imagePaths.length > 1 ? imagePaths : imagePaths[0]); }`;
const DRY = `if (process.env.X_DRYRUN) { const __st = await page.evaluate(() => ({ post: !!document.querySelector('[data-testid="tweetButton"]'), dis: (document.querySelector('[data-testid="tweetButton"]') || {}).disabled, removes: document.querySelectorAll('[aria-label*="削除"]').length, ta: (document.querySelector('[role="dialog"] textarea') || {value: ""}).value.length })); await page.close().catch(() => {}); await browser.close().catch(() => {}); out({ ok: true, dry: true, state: __st }); process.exit(0); }
    `;
for (const name of ["post-via-playwright.js", "post-comment.js"]) {
  const p = process.env.W + "/scripts/" + name;
  let s = fs.readFileSync(p, "utf8"); const orig = s;
  fs.writeFileSync(p + ".bak-x654", orig);
  const n1 = s.split(SEL_OLD).length - 1; s = s.split(SEL_OLD).join(SEL_NEW);
  const m = s.match(/page = await context\.newPage\(\);/);
  if (m && !s.includes("x654: 新しい投稿画面")) s = s.replace(/page = await context\.newPage\(\);/, "page = await context.newPage();\n    " + INIT.trim());
  log.push(name + ": selector 置換 " + n1 + " 件 / 初期スクリプト " + (m ? "追加" : "newPage が見つからず追加せず"));
  if (name === "post-via-playwright.js") {
    const a = s.indexOf("if (process.env.ALT_TEXTS_FILE) {"); const b = s.indexOf("\n    }\n\n    // 2026-05-15 v3: arm GraphQL");
    if (a > 0 && b > a) { s = s.slice(0, a) + ALT_NEW + s.slice(b); log.push("ALT ブロックを置換"); } else log.push("ALT ブロックの範囲が見つからない a=" + a + " b=" + b);
    if (s.includes(ATTACH_OLD)) { s = s.replace(ATTACH_OLD, ATTACH_NEW); log.push("添付をファイル選択経由に"); } else log.push("添付の行が見つからない");
    if (s.includes('step = "submit-via-keyboard";') && !s.includes("X_DRYRUN")) { s = s.replace('step = "submit-via-keyboard";', DRY + 'step = "submit-via-keyboard";'); log.push("DRYRUN を追加"); }
  }
  fs.writeFileSync(p, s);
}
console.log(log.join("\n"));
JS
{ echo "# 投稿・返信スクリプトを新しい画面に合わせる（$(date '+%F %T') JST）"; echo; echo '```'; W="$W" "$NODE_BIN" "$PATCH" 2>&1; echo '```'; echo; } > "$OUT"
rm -f "$PATCH"
echo "## 構文チェック" >> "$OUT"; echo '```' >> "$OUT"
BAD=0
for n in post-via-playwright post-comment; do
  cp "$W/scripts/$n.js" "$RDIR/.x654-check-$n.js"
  if "$NODE_BIN" --check "$RDIR/.x654-check-$n.js" >> "$OUT" 2>&1; then echo "$n: OK" >> "$OUT"; else echo "$n: 構文エラー → 元に戻す" >> "$OUT"; cp "$W/scripts/$n.js.bak-x654" "$W/scripts/$n.js"; BAD=1; fi
  rm -f "$RDIR/.x654-check-$n.js"
done
echo '```' >> "$OUT"
if [ "$BAD" = "0" ]; then
  IMGS="$(ls "$D"/x-subway-station-ranking-2026/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
  ALTF="$RDIR/.x654-alt.json"; printf '["x654 dry-run alt 1","x654 dry-run alt 2"]' > "$ALTF"
  TXT="$(printf 'x654 dry-run' | base64 | tr -d '\n')"
  echo "## DRYRUN（2 枚＋ALT・投稿しない）" >> "$OUT"; echo '```' >> "$OUT"
  ( cd "$W" && X_DRYRUN=1 ALT_TEXTS_FILE="$ALTF" "$NODE_BIN" scripts/post-via-playwright.js "$TXT" "$IMGS" > "$RDIR/.x654-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$RDIR/.x654-dry.txt"; break; }; sleep 2; done )
  tail -c 2500 "$RDIR/.x654-dry.txt" >> "$OUT"; rm -f "$RDIR/.x654-dry.txt" "$ALTF"
  echo '```' >> "$OUT"
fi
echo "投稿していない（X_DRYRUN）。LLM 不使用・\$0。" >> "$OUT"
head -c 1500 "$OUT"; exit 0
