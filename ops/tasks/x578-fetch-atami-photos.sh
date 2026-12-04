#!/bin/bash
# x578（2026-12-05・読むだけ＋写真の取得・$0）: 温泉ランキングの X の告知画像に、静岡の熱海温泉の写真が要る。
# 記事の photos/atami.jpg は福島の磐梯熱海温泉だった（Commons のファイル名で判明）ので使わない。Wikimedia Commons で「熱海（静岡）」の写真を探し、ライセンスつきで候補を $OPS_REPORT_DIR/x578/ に置く。何も押さない。LLM 不使用。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x578-fetch-atami-photos.md"; IMG="$RDIR/x578"; mkdir -p "$IMG"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{
echo "# 熱海（静岡）の写真を Commons で探す（$(date '+%Y-%m-%d %H:%M') JST・\$0）"
IMG="$IMG" "$NODE_BIN" -e '
const fs=require("fs");const IMG=process.env.IMG;
const api=q=>"https://commons.wikimedia.org/w/api.php?"+new URLSearchParams({format:"json",origin:"*",...q});
const H={"user-agent":"daily-hack-image-lookup/1.0 (contact via site)"};
(async()=>{
 const seen=new Map();
 for (const term of ["Atami Onsen Shizuoka","Atami hot spring town Shizuoka","熱海温泉 静岡","Atami Shizuoka cityscape","Atami Onsen street"]) {
  const r=await fetch(api({action:"query",list:"search",srsearch:term+" filetype:bitmap",srnamespace:"6",srlimit:"15"}),{headers:H}); const j=await r.json();
  for (const x of (j.query&&j.query.search)||[]) if(!seen.has(x.title)) seen.set(x.title,term);
 }
 console.log("候補の名前 "+seen.size+" 件");
 const titles=[...seen.keys()].filter(t=>!/Bandai/i.test(t)).slice(0,30);
 let kept=0;
 for (let i=0;i<titles.length && kept<6;i++) {
  const t=titles[i];
  const r=await fetch(api({action:"query",titles:t,prop:"imageinfo",iiprop:"url|extmetadata|size",iiurlwidth:"1280"}),{headers:H}); const j=await r.json();
  const p=Object.values((j.query&&j.query.pages)||{})[0]; const ii=p&&p.imageinfo&&p.imageinfo[0]; if(!ii) continue;
  const m=ii.extmetadata||{}; const lic=(m.LicenseShortName||{}).value||""; const artist=String((m.Artist||{}).value||"").replace(/<[^>]+>/g,"").trim();
  const desc=String((m.ImageDescription||{}).value||"").replace(/<[^>]+>/g,"").slice(0,120);
  if(!/^(CC0|CC BY|Public domain|PD)/i.test(lic)) { console.log("  除外（ライセンス）: "+t+" ["+lic+"]"); continue; }
  if(ii.width<1000) { console.log("  除外（小さい）: "+t); continue; }
  const u=ii.thumburl||ii.url; const b=Buffer.from(await (await fetch(u,{headers:H})).arrayBuffer());
  if(b.length<50000){ console.log("  除外（取れない）: "+t); continue; }
  kept++; const fn="atami-"+kept+".jpg"; fs.writeFileSync(IMG+"/"+fn,b);
  console.log("\n### "+fn+"\n- ファイル: "+t+"\n- 説明: "+desc+"\n- ライセンス: "+lic+"\n- 撮影者: "+artist+"\n- ページ: https://commons.wikimedia.org/wiki/"+encodeURIComponent(t.replace(/ /g,"_"))+"\n- 大きさ: "+ii.width+"x"+ii.height+" ／ 取れたバイト "+b.length);
 }
 console.log("\n残した写真 "+kept+" 枚");
})().catch(e=>console.log("ERR "+String(e.message).slice(0,200)));' 2>&1
echo; echo "**読むだけ（写真の取得のみ）。LLM 不使用（\$0）。**"
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
