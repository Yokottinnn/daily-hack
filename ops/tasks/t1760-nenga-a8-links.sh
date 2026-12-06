#!/bin/bash
# **年賀状記事 nenga-insatsu-hayawari-2027 用に、提携済み 3 案件（年賀状スクエア・挨拶状ドットコム・Rakpo）のテキストリンク・バナーのコードと案件ページの本文を取る（t1760）。** LLM 不使用・$0。
# 読むだけ。上限 100+80+70 秒（5 分以内）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1760-nenga-a8-links-a8-links.md"
REPO="${DAILY_HACK_REPO:-${BLOG_REPO:-$HOME/projects/anta-baka-x/blog}}"
mkdir -p "$RDIR/board"
{ echo "# A8 のバナーのコード（t1760-nenga-a8-links・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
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
SYNC="$RDIR/.asp-sync.mjs"; git -C "$REPO" show origin/main:scripts/asp/asp-sync.mjs > "$SYNC"
JS="$RDIR/.asp-probe.mjs"; git -C "$REPO" show origin/main:scripts/asp/asp-probe.mjs > "$JS"
echo '```text' >> "$OUT"
A8_IDS=s00000014454007,s00000007052003,s00000013309002 A8_OUT=a8banners-t1760-nenga-a8-links.json ASP_PROBE=a8banners OPS_REPORT_DIR="$RDIR" run_limited 100 "$NODE_BIN" "$JS" >> "$OUT" 2>&1; echo "probe rc=$?" >> "$OUT"
A8_IDS=s00000014454007,s00000007052003,s00000013309002 ASP_PROBE=a8evidence OPS_REPORT_DIR="$RDIR" run_limited 70 "$NODE_BIN" "$JS" >> "$OUT" 2>&1; echo "evidence rc=$?" >> "$OUT"
A8_IDS=s00000014454007,s00000007052003,s00000013309002 ASP_PROBE=a8links OPS_REPORT_DIR="$RDIR" run_limited 80 "$NODE_BIN" "$JS" >> "$OUT" 2>&1; echo "links rc=$?" >> "$OUT"
echo '```' >> "$OUT"

cat "$RDIR/asp-probe/a8banners.md" >> "$OUT" 2>/dev/null
cat "$RDIR/asp-probe/a8evidence.md" >> "$OUT" 2>/dev/null
cat "$RDIR/asp-probe/a8links.md" >> "$OUT" 2>/dev/null
head -c 9000 "$OUT"
