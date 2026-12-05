#!/bin/bash
# **3 店ボタンを本番の記事で押して、着いた先とアフィリエイトの印・商品の一致を確かめる（t1593・読むだけ・買わない）。**
# 2026-12-05 blog3: 本番に出た比較記事 2 本（ashimoto-panel-heater-2026・ashimoto-panel-heater-2026）の 3 店ボタンの遷移先を実物で確かめる。
# 1 タスク 5 分以内にするため、記事×店で 6 本に分けた（t1593〜t1595）。このタスクは記事=ashimoto-panel-heater-2026・店=rakuten。
# 本体は scripts/shop/verify-buttons.mjs（origin/main から取り出す）。写真は Mac の手元だけ（公開しない）。ログインが要るページの本文は保存しない。
# ## 費用（最上位ルール 2-B）: LLM 不使用。**1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1593"; SLUG="ashimoto-panel-heater-2026"; SHOPID="panel-heater"; STORE_ID="rakuten"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-verify-buttons-$SHOPID-$STORE_ID.md"
REPO="${DAILY_HACK_REPO:-${BLOG_REPO:-$HOME/projects/anta-baka-x/blog}}"
mkdir -p "$RDIR"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
{ echo "# 3 店ボタンの確認（$TID・$SLUG・$STORE_ID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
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
git -C "$REPO" fetch -q origin main 2>/dev/null || true
c=000
for i in $(seq 1 15); do c=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "https://daily-hack.fieldbeside.com/posts/$SLUG/"); [ "$c" = "200" ] && break; sleep 10; done
echo "- 本番の記事: HTTP $c" >> "$OUT"
JS="$RDIR/.shop-verify-$TID.mjs"; git -C "$REPO" show origin/main:scripts/shop/verify-buttons.mjs > "$JS"
SJ="$RDIR/.shop-$TID.json"; git -C "$REPO" show origin/main:src/data/shop/$SHOPID.json > "$SJ"
[ -s "$JS" ] || { echo "⚠️ scripts/shop/verify-buttons.mjs が main に無い" >> "$OUT"; cat "$OUT"; exit 1; }
( export SLUG="$SLUG" STORE="$STORE_ID" SHOP_JSON="$SJ" OUT_SUFFIX="-$TID" SHOT_PREFIX="$TID-" OPS_REPORT_DIR="$RDIR" VERIFY_BUDGET_MS=200000; run_limited 240 "$NODE_BIN" "$JS" ) >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
cat "$RDIR/shop-verify/$SLUG/report-$STORE_ID-$TID.md" >> "$OUT" 2>/dev/null || echo "（report-$STORE_ID-$TID.md が無い）" >> "$OUT"
rm -f "$JS" "$SJ"
cat "$OUT"
