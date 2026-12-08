#!/usr/bin/env node
// 百貨店の地図（日本地図の上に全国の百貨店の位置を点で打つ）を、パネル定義 ops/data/x-cards/dept-store-sales-ranking-2026.panels.json の 3 枚目に書く（2026-12-07）。
// 利用者のコメント「3枚目の画像として、日本中の百貨店がどこにあるかを日本地図の上でプロット。百貨店の定義を明確にした上で、全国に何箇所あるか可視化」。
// 素材（すべて Mac が読んだ実物・ops/heartbeat の reports/dept-map/）:
//   ・位置: 日本百貨店協会 会員百貨店リスト（files/list_jp.pdf）の 160 店舗（ops/data/dept-store/stores.json）→ 国土地理院の住所検索（geocoded.json・京都 2 店は kyoto-fix.json）
//   ・日本地図: dataofjapan/land の japan.geojson（地球地図日本由来・README では Public Domain）。輪郭を丸めて ops/data/dept-store/japan-simplified.json に置く
//   ・定義: 経済産業省 商業動態統計調査 丙調査票の記入要領（chosahyo_he_2026_youryou.pdf）
// 使い方: node scripts/gen-dept-map.mjs <japan.geojson か空文字> <geocoded.json>
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const [, , GEO, GC] = process.argv;
const SIMPLE = path.join(ROOT, "ops/data/dept-store/japan-simplified.json");
const FIX = path.join(ROOT, "ops/data/dept-store/kyoto-fix.json");
const PANELS = path.join(ROOT, "ops/data/x-cards/dept-store-sales-ranking-2026.panels.json");

let outlines;
if (GEO && fs.existsSync(GEO)) {
  const j = JSON.parse(fs.readFileSync(GEO, "utf8"));
  outlines = j.features.map((f) => {
    const g = f.geometry;
    const polys = g.type === "Polygon" ? [g.coordinates] : g.coordinates;
    const keep = [];
    for (const p of polys) {
      const ring = p[0];
      let a = 0; for (let i = 0; i < ring.length - 1; i++) a += ring[i][0] * ring[i + 1][1] - ring[i + 1][0] * ring[i][1];
      if (Math.abs(a / 2) < 0.004) continue; // 小さな島は落とす
      const out = [ring[0]];
      for (const pt of ring.slice(1)) { const l = out[out.length - 1]; if (Math.hypot(pt[0] - l[0], pt[1] - l[1]) >= 0.015) out.push(pt); }
      if (out.length >= 4) keep.push(out.map(([x, y]) => [Math.round(x * 100) / 100, Math.round(y * 100) / 100]));
    }
    return { name: f.properties.nam_ja, polys: keep };
  });
  fs.writeFileSync(SIMPLE, JSON.stringify(outlines));
} else outlines = JSON.parse(fs.readFileSync(SIMPLE, "utf8"));

const stores = JSON.parse(fs.readFileSync(GC, "utf8"));
const fix = fs.existsSync(FIX) ? JSON.parse(fs.readFileSync(FIX, "utf8")) : {};
for (const s of stores) { const k = s.region + "-" + s.serial; if (s.lat == null && fix[k]) { s.lat = fix[k].lat; s.lon = fix[k].lon; } }
const ok = stores.filter((s) => s.lat != null);
const miss = stores.length - ok.length;

const W = 1080;
const MAP = { x: 30, y: 215, w: 720, h: 690 };
const lat0 = 45.7, lat1 = 30.9, lon0 = 128.9, lon1 = 146.0, c = Math.cos(37.5 * Math.PI / 180);
const k = Math.min(MAP.h / (lat0 - lat1), MAP.w / ((lon1 - lon0) * c));
const px = (lon, lat) => [MAP.x + (lon - lon0) * c * k, MAP.y + (lat0 - lat) * k];
const OKI = { box: { x: 340, y: 745, w: 150, h: 150 }, lon0: 127.4, lat0: 27.0, k: 125 };
const isOki = (lat) => lat < 28.5;
const pxOki = (lon, lat) => [OKI.box.x + 12 + (lon - OKI.lon0) * c * OKI.k, OKI.box.y + 12 + (OKI.lat0 - lat) * OKI.k];
const proj = (lon, lat) => (isOki(lat) ? pxOki(lon, lat) : px(lon, lat));

let paths = "";
for (const o of outlines) {
  const oki = o.name === "沖縄県";
  for (const ring of o.polys) paths += '<path d="M' + ring.map(([x, y]) => (oki ? pxOki(x, y) : px(x, y)).map((v) => v.toFixed(1)).join(",")).join("L") + 'Z"/>';
}
const regionOrder = ["北海道", "東北", "関東", "中部", "近畿", "中国四国", "九州"];
const cnt = Object.fromEntries(regionOrder.map((r) => [r, stores.filter((s) => s.region === r).length]));
let dots = "";
for (const s of ok) { const [x, y] = proj(s.lon, s.lat); if (x < 0 || x > W || y < 0 || y > 1080) continue; dots += `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="6.2"/>`; }
const svg = `<svg class="map" viewBox="0 0 ${W} 1080" width="${W}" height="1080" xmlns="http://www.w3.org/2000/svg"><g class="land">${paths}</g><rect class="okibox" x="${OKI.box.x}" y="${OKI.box.y}" width="${OKI.box.w}" height="${OKI.box.h}" rx="10"/><g class="dots">${dots}</g></svg>`;
const regionList = regionOrder.map((r) => `<li><span>${r === "中国四国" ? "中国・四国" : r}</span><b>${cnt[r]}</b></li>`).join("");
const html = `<div class="w">${svg}<div class="hd"><div class="k">日本百貨店協会の会員の百貨店</div><div class="t">百貨店は全国に<em>${stores.length}店舗</em></div></div><div class="side"><div class="num">${stores.length}<small>店舗</small></div><ul>${regionList}</ul></div><div class="def"><b>ここでの百貨店</b>＝日本百貨店協会の会員の店舗。経産省の統計の定義は、従業者50人以上で売場面積が特別区・政令指定都市3,000㎡以上、その他1,500㎡以上</div></div>`;
const css = [
  "main{padding:0;height:1080px;display:block}",
  ".w{position:relative;height:1080px;width:1080px;background:#2A1923;color:#fff;overflow:hidden}",
  ".map{position:absolute;left:0;top:0}",
  ".land path{fill:#46293A;stroke:#7a5470;stroke-width:1.2;stroke-linejoin:round}",
  ".okibox{fill:none;stroke:#7a5470;stroke-width:2;stroke-dasharray:6 6}",
  ".dots circle{fill:#F5C518;fill-opacity:.82;stroke:#2A1923;stroke-width:1.4}",
  ".hd{position:absolute;left:44px;top:34px;right:44px}",
  ".k{display:inline-block;font-size:30px;font-weight:900;color:#2A1923;background:#F5C518;border-radius:999px;padding:6px 22px}",
  ".t{margin-top:16px;font-size:74px;font-weight:900;line-height:1.1}.t em{font-style:normal;color:#FF7FAF}",
  ".side{position:absolute;right:36px;top:262px;width:262px}",
  ".num{font-size:118px;font-weight:900;line-height:1;color:#F5C518;white-space:nowrap}.num small{font-size:32px;margin-left:2px;color:#fff}",
  ".side ul{list-style:none;margin:14px 0 0;padding:0}",
  ".side li{display:flex;justify-content:space-between;align-items:baseline;font-size:30px;font-weight:700;padding:5px 0;border-bottom:2px solid rgba(255,255,255,.18)}",
  ".side li b{font-size:36px;color:#F5C518}",
  ".def{position:absolute;left:44px;right:44px;bottom:30px;background:rgba(255,255,255,.12);border-radius:16px;padding:16px 24px;font-size:26px;line-height:1.5;font-weight:500}",
  ".def b{color:#F5C518}",
].join("\n");
const alt = `日本百貨店協会の会員の百貨店 ${stores.length} 店舗の場所を日本地図に点で示した図（北海道 ${cnt["北海道"]}・東北 ${cnt["東北"]}・関東 ${cnt["関東"]}・中部 ${cnt["中部"]}・近畿 ${cnt["近畿"]}・中国四国 ${cnt["中国四国"]}・九州 ${cnt["九州"]}）。百貨店の定義は経産省の商業動態統計調査（丙調査票）の記入要領による。位置は各店の住所を国土地理院の住所検索で調べた。地図は地球地図日本（国土地理院）をもとにした都道府県の輪郭（パブリックドメイン）。`;
const P = JSON.parse(fs.readFileSync(PANELS, "utf8"));
const panel = { file: "3-map.jpg", kind: "html", noHeader: true, html, css, alt };
const i = P.panels.findIndex((p) => p.file === "3-map.jpg");
if (i >= 0) P.panels[i] = panel; else P.panels.push(panel);
fs.writeFileSync(PANELS, JSON.stringify(P, null, 2) + "\n");
console.log(`店舗 ${stores.length} / 位置あり ${ok.length} / 位置なし ${miss}。パネルを書いた`);
