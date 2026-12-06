#!/bin/bash
# **3 店ボタンを本番の記事で押して、着いた先とアフィリエイトの印・商品の一致を確かめる（t1703・読むだけ・買わない）。**
# 2026-12-05 blog3: 比較記事 55 本のうちLOHACO から Yahoo! 本体へ切り替えた 5 ボタンの確認。1 タスク 5 分以内にするため、記事×店の組を 20 個前後ずつに分けた（t1650〜）。
# 本体は scripts/shop/verify-buttons.mjs（origin/main から取り出す）。写真は Mac の手元だけ（公開しない）。ログインが要るページの本文は保存しない。
# ## 費用（最上位ルール 2-B）: LLM 不使用。**1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1703"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-verify-shop-b.md"
REPO="${DAILY_HACK_REPO:-${BLOG_REPO:-$HOME/projects/anta-baka-x/blog}}"
mkdir -p "$RDIR"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
{ echo "# 3 店ボタンの確認（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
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
JS="$RDIR/.shop-verify-$TID.mjs"; git -C "$REPO" show origin/main:scripts/shop/verify-buttons.mjs > "$JS"
[ -s "$JS" ] || { echo "⚠️ scripts/shop/verify-buttons.mjs が main に無い" >> "$OUT"; cat "$OUT"; exit 1; }
JOBS=(
  "denkidai-setsuyaku-koshiki-2026|winter-heating|yahoo|1|xrc84"
  "electric-toothbrush-comparison-2026|toothbrush-head|yahoo|1|eb50rb-8-el"
  "senmenjo-heater-boteki-2026|senmenjo-heater|yahoo|3|4550533321616|4550533321203|op-67413"
)
START=$(date +%s)
for J in "${JOBS[@]}"; do
  IFS='|' read -r SLUG SERIES STORE_ID N M1 M2 M3 <<< "$J"
  MATCH_ARG="$M1${M2:+|$M2}${M3:+|$M3}"
  REM=$(( 280 - ( $(date +%s) - START ) ))
  if [ "$REM" -lt 40 ]; then echo "- ⚠️ 時間切れで $SLUG / $STORE_ID（$N 個）を残した" >> "$OUT"; continue; fi
  c=000
  for i in 1 2 3; do c=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "https://daily-hack.fieldbeside.com/posts/$SLUG/"); [ "$c" = "200" ] && break; sleep 5; done
  echo "- $SLUG / $STORE_ID: 本番の記事 HTTP $c・ボタン $N 個" >> "$OUT"
  SJ=""
  for S in ${SERIES//,/ }; do
    F="$RDIR/.shop-$TID-$S.json"; git -C "$REPO" show origin/main:src/data/shop/$S.json > "$F" 2>/dev/null
    [ -s "$F" ] && SJ="${SJ:+$SJ,}$F"
  done
  ( export SLUG="$SLUG" STORE="$STORE_ID" MATCH="$MATCH_ARG" SHOP_JSON="$SJ" OUT_SUFFIX="-$TID" SHOT_PREFIX="$TID-" OPS_REPORT_DIR="$RDIR" VERIFY_BUDGET_MS=$(( (REM - 30) * 1000 )); run_limited $(( REM - 10 )) "$NODE_BIN" "$JS" ) >> "$OUT" 2>&1
  echo "- rc=$?（$SLUG / $STORE_ID）" >> "$OUT"
  cat "$RDIR/shop-verify/$SLUG/report-$STORE_ID-retry-$TID.md" >> "$OUT" 2>/dev/null || echo "（report-$STORE_ID-retry-$TID.md が無い）" >> "$OUT"
  rm -f $RDIR/.shop-$TID-*.json
done
rm -f "$JS"
cat "$OUT"
