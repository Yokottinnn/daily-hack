#!/bin/bash
# **Yahoo! で商品が見つからない 9 件を、緩めたキーワードで引く（t1713・読むだけ・買わない・LLM 不使用）**
# 2026-12-06 blog3: 3 店ボタンで Yahoo! の 9 件が見つからない。型番を緩めたキーワードで同じ商品の別の売り場があるかを API で確かめる。
# 鍵は Keychain から読み、出力しない。Yahoo! ショッピングの API は課金なし。
# ## 費用（最上位ルール 2-B）: **1 回 $0・1 日 $0・1 か月 $0**（1 回きり）
set -uo pipefail
TID="t1713"
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/$TID-yahoo9-variant-search.md"
mkdir -p "$RDIR"
{ echo "# Yahoo! で見つからない 9 件の別キーワード検索（$TID・**\$0**）"; echo; echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"; echo; } > "$OUT"
NODE_BIN=/opt/homebrew/bin/node; [ -x "$NODE_BIN" ] || NODE_BIN="$(command -v node || true)"
[ -n "$NODE_BIN" ] || { echo "⚠️ node が無い" >> "$OUT"; cat "$OUT"; exit 0; }
JS="$RDIR/.t1713.mjs"
cat > "$JS" <<'JSEOF'
const ITEMS = [
  { id: 'yamazen-yktpd15', qs: ['YKTPD-15', 'くるみケット YKTPD-15', '山善 くるみケット Over Air', 'YKTPD15'] },
  { id: 'yamazen-yhkpd43', qs: ['YHK-PD43', 'くるみケット YHK-PD43', '山善 くるみケット LIGHT', 'YHKPD43'] },
  { id: 'philips-hx7421', qs: ['HX7421/11', 'HX7421', 'ソニッケアー 7100 HX7421', 'フィリップス ソニッケアー 7100'] },
  { id: 'beelicious-af4007', qs: ['AF-ZE4007', 'Beelicious ノンフライヤー', 'ビーリシャス ノンフライヤー'] },
  { id: 'epeios-epao248', qs: ['EPAO248', 'EPEIOS エアフライヤー', 'EPEIOS ガラス エアフライヤー'] },
  { id: 'msi-272qp', qs: ['MAG 272QP QD-OLED X24', 'MSI MAG 272QP', '272QP X24', 'MSI QD-OLED 27インチ 272QP'] },
  { id: 'braun-70-n1200s', qs: ['70-N1200s', 'ブラウン シリーズ7 70-N1200s', '70-N1200', 'ブラウン 密着シリーズ7'] },
  { id: 'twinbird-cm-d495b', qs: ['CM-D495B', 'ツインバード CM-D495', '匠バリスタ エスプレッソマシン', 'ツインバード エスプレッソ'] },
  { id: 'moflin-pe-m11', qs: ['Moflin PE-M11', 'モフリン', 'Moflin', 'カシオ モフリン PE-M11'] },
];
const APP = process.env.YAHOO_APP_ID || '';
if (!APP) { console.log('YAHOO_APP_ID が無い'); process.exit(0); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const mask = (s) => String(s).replace(/[A-Za-z0-9_-]{24,}/g, '［伏せた］').slice(0, 200);
const EP = 'https://shopping.yahooapis.jp/ShoppingWebService/V3/itemSearch';
const out = [];
const t0 = Date.now();
for (const it of ITEMS) {
  for (const q of it.qs) {
    if (Date.now() - t0 > 250000) { console.log('時間切れ'); process.exit(0); }
    const p = new URLSearchParams({ appid: APP, query: q, results: '10', sort: '+price' });
    let j;
    try { const r = await fetch(EP + '?' + p, { headers: { 'User-Agent': 'daily-hack-shop/1.0' } }); const t = await r.text(); j = r.ok ? JSON.parse(t) : { error: 'HTTP ' + r.status + ' ' + mask(t) }; } catch (e) { j = { error: mask(e.message) }; }
    const hs = (j.hits || []).slice(0, 8).map((h) => ({ n: String(h.name).slice(0, 70), p: h.price, s: h.seller && h.seller.name, st: h.inStock, u: String(h.url).split('?')[0] }));
    console.log('\n### ' + it.id + ' / ' + q + ' → ' + (j.error ? j.error : (j.hits || []).length + ' 件'));
    for (const h of hs) console.log('- ' + h.p + '円 ' + (h.st ? '在庫あり' : '在庫なし') + ' ' + h.s + ' | ' + h.n + ' | ' + h.u);
    out.push({ id: it.id, q, hits: hs });
    await sleep(2000);
  }
}
console.log('\n```json\n' + JSON.stringify(out) + '\n```');
JSEOF
export YAHOO_APP_ID="$(security find-generic-password -s dailyhack-yahoo-shopping -a clientId -w 2>/dev/null)"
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
run_limited 270 "$NODE_BIN" "$JS" >> "$OUT" 2>&1
echo "- rc=$?" >> "$OUT"
rm -f "$JS"
cat "$OUT"
