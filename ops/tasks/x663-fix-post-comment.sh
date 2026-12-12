#!/bin/bash
# x663（2026-12-12）: x662 で読んだ post-comment.js は、新しい投稿画面（textarea 型）で 3 か所で落ちる。① 入力欄のフォーカス確認が contenteditable 前提 ② 打った文字の照合が innerText 前提（textarea は value） ③ x657 で直したはずの aria-disabled の固定が、post-comment.js の目印付けには残っている。直して、自分の投稿のページで DRYRUN（返信は押さない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; W="$HOME/.openclaw/workspace"
OUT="$RDIR/x663-fix-post-comment.md"; mkdir -p "$RDIR"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
PATCH="$RDIR/.x663-patch.cjs"
cat > "$PATCH" <<'JS'
const fs = require("fs"); const log = [];
const p = process.env.W + "/scripts/post-comment.js"; let s = fs.readFileSync(p, "utf8"); fs.writeFileSync(p + ".bak-x663", s);
const rep = (a, b, label) => { if (s.includes(a)) { s = s.split(a).join(b); log.push(label + ": 置換"); } else log.push(label + ": 見つからない"); };
rep(`return !!a && a.getAttribute && a.getAttribute("contenteditable") === "true";`, `return !!a && a.getAttribute && (a.getAttribute("contenteditable") === "true" || a.tagName === "TEXTAREA");`, "フォーカス確認");
rep(`return t ? (t.innerText || t.textContent || "") : "";`, `return t ? (t.value || t.innerText || t.textContent || "") : "";`, "打った文字の照合");
rep(`b.setAttribute("aria-disabled", (b.disabled || b.getAttribute("aria-disabled") === "true") ? "true" : "false")`, `b.setAttribute("aria-disabled", b.disabled ? "true" : "false")`, "aria-disabled の固定");
const A = `step = "arm-response-listener";`;
if (s.includes(A) && !s.includes("X_DRYRUN")) { s = s.replace(A, `if (process.env.X_DRYRUN) { const __st = await page.evaluate(() => { const b = document.querySelector('[data-testid="tweetButtonInline"]') || document.querySelector('[data-testid="tweetButton"]'); const t = document.querySelector('textarea[aria-label^="返信をポスト"], [role="dialog"] textarea'); return { btn: !!b, btnDisabled: b ? b.disabled : null, ariaDisabled: b ? b.getAttribute("aria-disabled") : null, ta: t ? t.value.length : -1 }; }); await page.close().catch(() => {}); await browser.close().catch(() => {}); out({ ok: true, dry: true, state: __st }); process.exit(0); }\n    ` + A); log.push("DRYRUN を追加"); } else log.push("DRYRUN は追加せず");
fs.writeFileSync(p, s); console.log(log.join("\n"));
JS
{ echo "# post-comment.js を新しい画面に合わせる（$(date '+%F %T') JST）"; echo; echo '```'; W="$W" "$NODE_BIN" "$PATCH" 2>&1; echo '```'; echo; } > "$OUT"
rm -f "$PATCH"
cp "$W/scripts/post-comment.js" "$RDIR/.x663-check.js"
echo '```' >> "$OUT"
if "$NODE_BIN" --check "$RDIR/.x663-check.js" >> "$OUT" 2>&1; then echo "構文 OK" >> "$OUT"; BAD=0; else echo "構文エラー → 元に戻す" >> "$OUT"; cp "$W/scripts/post-comment.js.bak-x663" "$W/scripts/post-comment.js"; BAD=1; fi
rm -f "$RDIR/.x663-check.js"; echo '```' >> "$OUT"
if [ "$BAD" = "0" ]; then
  TXT="$(printf 'x663 dry-run' | base64 | tr -d '\n')"
  echo "## DRYRUN（自分の投稿のページ・返信は押さない）" >> "$OUT"; echo '```' >> "$OUT"
  ( cd "$W" && X_DRYRUN=1 REPLY_LIKE=off "$NODE_BIN" scripts/post-comment.js "$TXT" "https://x.com/heng_ji31590/status/2130645642733351261" > "$RDIR/.x663-dry.txt" 2>&1 & PID=$!; T0=$(date +%s); while kill -0 "$PID" 2>/dev/null; do [ $(( $(date +%s) - T0 )) -ge 150 ] && { kill "$PID" 2>/dev/null; echo "150 秒で打ち切り" >> "$RDIR/.x663-dry.txt"; break; }; sleep 2; done )
  tail -c 2500 "$RDIR/.x663-dry.txt" | sed -E 's/@[A-Za-z0-9_]{2,15}/@<伏せ>/g' >> "$OUT"; rm -f "$RDIR/.x663-dry.txt"; echo '```' >> "$OUT"
fi
echo "返信は押していない（X_DRYRUN）。LLM 不使用・\$0。" >> "$OUT"
head -c 1500 "$OUT"; exit 0
