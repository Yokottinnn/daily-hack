#!/bin/bash
# **年賀状の比較記事（nenga-insatsu-hayawari-2027）に使う A8 の年賀状・印刷 7 件に提携申請する（t1750）。** 年賀状スクエア・しまうまプリント・ラクスル・年賀家族2027・おたより本舗・挨拶状ドットコム・Rakpo。LLM 不使用・**$0**。
# 2026-12-07 利用者が「結果を読んで、取れる案件に申請する」を選んだ。探したのは t1701。申請の都度の確認は要らない（CLAUDE.md・決定ログ 2026-10-31）。1 件ごとに 8 秒あける。
# 年賀状は 12 月中旬〜下旬が締切の目安。提携が取れたら記事の成果リンクに入れる。
# 再認証の画面は asp-probe.mjs の a8Reauth が Keychain で通す。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1750-a8-apply-nenga-a8-apply.md"
REPO="${DAILY_HACK_REPO:-${BLOG_REPO:-$HOME/projects/anta-baka-x/blog}}"
mkdir -p "$RDIR"
{ echo "# A8 の提携申請 7 件（t1750-a8-apply-nenga・**\$0**）"; echo ""; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo ""; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
git -C "$REPO" fetch -q origin main 2>/dev/null || true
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
echo '```text' >> "$OUT"
JS="$RDIR/.asp-probe.mjs"
git -C "$REPO" show origin/main:scripts/asp/asp-probe.mjs > "$JS"
A8_GAP_MS=8000 A8_IDS=s00000014454007,s00000007448003,s00000013809014,s00000013963004,s00000018412001,s00000007052003,s00000013309002 ASP_PROBE=a8apply OPS_REPORT_DIR="$RDIR" run_limited 280 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
RC=$?
echo '```' >> "$OUT"; echo "rc=$RC / $(wc -c < "$OUT") bytes" >> "$OUT"
cat "$RDIR/asp-probe/a8apply.md" >> "$OUT" 2>/dev/null; cp "$RDIR/asp-probe/a8apply.md" "$RDIR/asp-probe/a8apply-t1750-a8-apply-nenga.md" 2>/dev/null
head -c 6000 "$OUT"
