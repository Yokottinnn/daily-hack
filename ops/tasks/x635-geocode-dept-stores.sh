#!/bin/bash
# x635（2026-12-07）: 日本百貨店協会の会員百貨店リスト（160 店舗・list_jp.pdf・協会の地方別の合計と一致）の住所から、国土地理院の住所検索（鍵なし）で緯度経度を出す。読むだけ・外へは書かない・費用 $0・LLM 不使用。
# 結果は dept-map/geocoded.json に置く（次で日本地図の画像にする）。1 件ずつ 0.4 秒あける。
set -uo pipefail
REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
OUT="${OPS_REPORT_DIR:-/tmp}/x635-geocode-dept-stores.md"; DM="${OPS_REPORT_DIR:-/tmp}/dept-map"; mkdir -p "$DM"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
git -C "$REPO" fetch -q origin main 2>/dev/null || true
git -C "$REPO" show origin/main:ops/data/dept-store/stores.json > "$DM/.stores-in.json" 2>/dev/null
{
echo "# 百貨店 160 店舗の位置（国土地理院の住所検索）（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
echo; echo '```'
"$NODE_BIN" -e '
const fs=require("fs");const dm=process.argv[1];
const stores=JSON.parse(fs.readFileSync(dm+"/.stores-in.json","utf8"));
const sleep=(ms)=>new Promise(r=>setTimeout(r,ms));
(async()=>{
  const out=[];let ok=0;const bad=[];const t0=Date.now();
  for(const s of stores){
    if(Date.now()-t0>240000){bad.push(s.region+"-"+s.serial+" 時間切れ");continue}
    let hit=null;
    try{
      const q=encodeURIComponent(s.addr);
      const r=await fetch("https://msearch.gsi.go.jp/address-search/AddressSearch?q="+q,{signal:AbortSignal.timeout(15000)});
      const j=await r.json();
      if(Array.isArray(j)&&j.length){const f=j[0];hit={lon:f.geometry.coordinates[0],lat:f.geometry.coordinates[1],title:f.properties.title}}
    }catch(e){}
    if(hit){ok++;out.push({region:s.region,serial:s.serial,name:s.name,addr:s.addr,zip:s.zip,lon:hit.lon,lat:hit.lat,hit:hit.title})}
    else{bad.push(s.region+"-"+s.serial+" "+s.addr);out.push({region:s.region,serial:s.serial,name:s.name,addr:s.addr,zip:s.zip,lon:null,lat:null,hit:null})}
    await sleep(400);
  }
  fs.writeFileSync(dm+"/geocoded.json",JSON.stringify(out));JSON.parse(fs.readFileSync(dm+"/geocoded.json","utf8"));
  console.log("対象 "+stores.length+" 件 / 位置が取れた "+ok+" 件 / 取れない "+bad.length+" 件");
  bad.slice(0,30).forEach(b=>console.log("  取れない: "+b));
  // 取れた位置が日本の範囲に入っているか
  const out2=out.filter(o=>o.lat!==null&&(o.lat<24||o.lat>46||o.lon<122||o.lon>146));console.log("範囲外 "+out2.length+" 件");
})();
' "$DM" 2>&1
echo '```'
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
