#!/bin/bash
# **3 店ボタンを本番の記事で押して、着いた先とアフィリエイトの印・商品の一致を確かめる（t1634・読むだけ・買わない）。**
# 2026-12-05 blog3: 本番に出ている比較記事（ファイル名順の前半 28 本）の 3 店ボタンの遷移先を実物で確かめる（前半 25/35）。
# 1 タスク 5 分以内にするため（最上位ルール 15）、記事×店の単位で束ねた。見積もり 202 秒（1 ボタン 9 秒＋記事ごと 10 秒）。
# 対象: facial-device-comparison-2026:yahoo(6) / facial-device-comparison-2026:amazon(6) / fitbit-air-screenless-band-2026:rakuten(3) / fitbit-air-screenless-band-2026:yahoo(3)
# 本体は scripts/shop/verify-buttons.mjs（origin/main から取り出す）。写真は Mac の手元だけ（公開しない）。ログインが要るページの本文は保存しない。
# ## 費用（最上位ルール 2-B）: LLM 不使用。**1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1634"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-verify-shop-a-25.md"
REPO="${DAILY_HACK_REPO:-${BLOG_REPO:-$HOME/projects/anta-baka-x/blog}}"
mkdir -p "$RDIR"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
{ echo "# 3 店ボタンの確認（$TID・前半 25/35・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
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
# 1 記事×1 店ぶん。引数: 記事 店 商品データ（, 区切り）見積もり秒
verify_one() {
  local SLUG="$1" STORE_ID="$2" SERIES="$3" EST="$4" c=000 i SJ="" s f
  for i in 1 2 3; do c=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "https://daily-hack.fieldbeside.com/posts/$SLUG/"); [ "$c" = "200" ] && break; sleep 5; done
  echo "" >> "$OUT"; echo "## $SLUG・$STORE_ID（本番の記事: HTTP $c）" >> "$OUT"
  for s in ${SERIES//,/ }; do
    f="$RDIR/.shop-$TID-$s.json"; git -C "$REPO" show origin/main:src/data/shop/$s.json > "$f" 2>/dev/null
    [ -s "$f" ] && SJ="${SJ:+$SJ,}$f"
  done
  ( export SLUG="$SLUG" STORE="$STORE_ID" SHOP_JSON="$SJ" OUT_SUFFIX="-$TID" SHOT_PREFIX="$TID-" OPS_REPORT_DIR="$RDIR" VERIFY_BUDGET_MS=$(( (EST + 20) * 1000 )); run_limited $(( EST + 60 )) "$NODE_BIN" "$JS" ) >> "$OUT" 2>&1
  echo "- rc=$?" >> "$OUT"
  for f in ${SJ//,/ }; do rm -f "$f"; done
  cat "$RDIR/shop-verify/$SLUG/report-$STORE_ID-$TID.md" >> "$OUT" 2>/dev/null || echo "（report-$STORE_ID-$TID.md が無い）" >> "$OUT"
}
verify_one "facial-device-comparison-2026" "yahoo" "facial-device" 64
verify_one "facial-device-comparison-2026" "amazon" "facial-device" 64
verify_one "fitbit-air-screenless-band-2026" "rakuten" "screenless-band" 37
verify_one "fitbit-air-screenless-band-2026" "yahoo" "screenless-band" 37
rm -f "$JS"
cat "$OUT"
