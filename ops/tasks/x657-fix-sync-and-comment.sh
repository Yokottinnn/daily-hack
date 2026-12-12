#!/bin/bash
# x657（2026-12-12）: x656 の診断で、「ポスト」ボタンは実際には押せる（disabled=false）のに、x654 の目印付けが aria-disabled を "true" のまま固定していた（自分の値を読み返すバグ）と分かった。disabled だけを見るよう直す。あわせて post-comment.js にも初期スクリプトを入れる（そこは ctx.newPage()）。そのあと DRYRUN（投稿しない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"; D="$W/data"
OUT="$RDIR/x657-fix-sync-and-comment.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
PATCH="$RDIR/.x657-patch.cjs"
cat > "$PATCH" <<'JS'
const fs = require("fs"); const log = [];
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
const BAD = `b.setAttribute("aria-disabled", (b.disabled || b.getAttribute("aria-disabled") === "true") ? "true" : "false")`;
const GOOD = `b.setAttribute("aria-disabled", b.disabled ? "true" : "false")`;
for (const name of ["post-via-playwright.js", "post-comment.js"]) {
  const p = process.env.W + "/scripts/" + name; let s = fs.readFileSync(p, "utf8"); fs.writeFileSync(p + ".bak-x657", s);
  const n = s.split(BAD).length - 1; s = s.split(BAD).join(GOOD); log.push(name + ": sync 修正 " + n + " 件");
  if (!s.includes("x654: 新しい投稿画面")) {
    if (/page = await ctx\.newPage\(\);/.test(s)) { s = s.replace(/page = await ctx\.newPage\(\);/, "page = await ctx.newPage();\n    " + INIT.slice(INIT.indexOf("await page.addInitScript")).replace(/`;\s*$/, "").trim()); log.push(name + ": 初期スクリプトを追加（ctx）"); }
    else log.push(name + ": 初期スクリプトの挿入先なし");
  }
  fs.writeFileSync(p, s);
}
console.log(log.join("\n"));
JS
{ echo "# 目印付けの aria-disabled 固定を直す（$(date '+%F %T') JST）"; echo; echo '```'; W="$W" "$NODE_BIN" "$PATCH" 2>&1; echo '```'; echo; } > "$OUT"
rm -f "$PATCH"
echo "## 構文チェック" >> "$OUT"; echo '```' >> "$OUT"; BAD=0
for n in post-via-playwright post-comment; do
  cp "$W/scripts/$n.js" "$RDIR/.x657-check-$n.js"
  if "$NODE_BIN" --check "$RDIR/.x657-check-$n.js" >> "$OUT" 2>&1; then echo "$n: OK" >> "$OUT"; else echo "$n: 構文エラー → 元に戻す" >> "$OUT"; cp "$W/scripts/$n.js.bak-x657" "$W/scripts/$n.js"; BAD=1; fi
  rm -f "$RDIR/.x657-check-$n.js"
done
echo '```' >> "$OUT"
if [ "$BAD" = "0" ]; then
  IMGS="$(ls "$D"/x-subway-station-ranking-2026/*.jpg 2>/dev/null | head -2 | paste -sd, -)"
  ALTF="$RDIR/.x657-alt.json"; printf '["x657 dry-run alt 1","x657 dry-run alt 2"]' > "$ALTF"
  TXT="$(printf 'x657 dry-run' | base64 | tr -d '\n')"
  echo "## DRYRUN（2 枚＋ALT・投稿しない）" >> "$OUT"; echo '```' >> "$OUT"
  ( cd "$W" && X_DRYRUN=1 ALT_TEXTS_FILE="$ALTF" "$NODE_BIN" scripts/post-via-playwright.js "$TXT" "$IMGS" > "$RDIR/.x657-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 200 ] && { kill "$PID" 2>/dev/null; echo "200 秒で打ち切り" >> "$RDIR/.x657-dry.txt"; break; }; sleep 2; done )
  tail -c 2500 "$RDIR/.x657-dry.txt" >> "$OUT"; rm -f "$RDIR/.x657-dry.txt" "$ALTF"; echo '```' >> "$OUT"
fi
echo "投稿していない（X_DRYRUN）。LLM 不使用・\$0。" >> "$OUT"
head -c 1500 "$OUT"; exit 0
