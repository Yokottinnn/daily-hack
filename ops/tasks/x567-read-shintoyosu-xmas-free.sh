#!/bin/bash
# x567（2026-11-30・読むだけ・$0）: 東京クリスマスマーケット新豊洲の「11/30〜12/4 入場無料（くしゅまる誕生日）」を公式で確かめる。
# 公式 X（2126919875247657356）の全文と画像、tokyochristmas.net のお知らせ、PR TIMES（会社 47941）の新しいリリースを読む。マグのプレゼントが公式にあるかも見る。
# 何も押さない・ログインしない。LLM 不使用。画像は $OPS_REPORT_DIR/x567/ に置く（公式の画像）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x567-read-shintoyosu-xmas-free.md"; IMG="$RDIR/x567"; mkdir -p "$IMG"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{
echo "# 新豊洲のクリスマスマーケット 入場無料を公式で確かめる（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
IMG="$IMG" "$NODE_BIN" -e '
const fs=require("fs");const IMG=process.env.IMG;
const KW=/無料|くしゅまる|誕生|11月30日|11\/30|12月4日|12\/4|マグ|プレゼント|入場/;
const strip=h=>h.replace(/<script[\s\S]*?<\/script>/gi,"").replace(/<style[\s\S]*?<\/style>/gi,"").replace(/<br\s*\/?>/gi,"\n").replace(/<\/(p|li|div|h\d|dd|dt|tr)>/gi,"\n").replace(/<[^>]+>/g,"").replace(/&nbsp;/g," ").replace(/&amp;/g,"&").replace(/&#x?[0-9a-f]+;/gi,"");
const get=async u=>{try{const r=await fetch(u,{headers:{"user-agent":"Mozilla/5.0"}});return [r.status,await r.text()]}catch(e){return [0,String(e.message)]}};
(async()=>{
 console.log("\n## 公式 X の全文（syndication）\n```");
 const tok=((Number(2126919875247657356n)/1e15)*Math.PI).toString(36).replace(/(0+|\.)/g,"");
 const [s,t]=await get("https://cdn.syndication.twimg.com/tweet-result?id=2126919875247657356&lang=ja&token="+tok);
 let j=null;try{j=JSON.parse(t)}catch(_){}
 if(j){console.log("HTTP "+s+" ／ "+(j.user&&j.user.name)+" ／ "+j.created_at);console.log(j.text);
  const ph=(j.photos||[]).map(p=>p.url);console.log("画像: "+ph.length+" 枚");
  for(let i=0;i<ph.length;i++){const r=await fetch(ph[i]+"?name=large");const b=Buffer.from(await r.arrayBuffer());fs.writeFileSync(IMG+"/official-"+(i+1)+".jpg",b);console.log("  official-"+(i+1)+".jpg "+b.length+" bytes");}
 } else console.log("HTTP "+s+" 読めない "+t.slice(0,200));
 console.log("```");
 for (const u of ["https://tokyochristmas.net/","https://tokyochristmas.net/news/","https://tokyochristmas.net/shintoyosu/","https://prtimes.jp/main/html/searchrlp/company_id/47941"]) {
  const [s2,h]=await get(u);const lines=strip(h).split(/\n+/).map(x=>x.trim()).filter(Boolean);
  console.log("\n## "+u+"（HTTP "+s2+"・"+lines.length+" 行）\n```");
  let n=0;for(const l of lines){if(KW.test(l)&&l.length<400){n++;if(n<=30)console.log(l)}}
  console.log("（当たった行 "+n+"）\n```");
  if(u.includes("prtimes")){const ids=[...new Set([...h.matchAll(/\/main\/html\/rd\/p\/(\d+\.000047941)\.html/g)].map(m=>m[1]))].slice(0,4);
   for(const id of ids){const [s3,h3]=await get("https://prtimes.jp/main/html/rd/p/"+id+".html");const L=strip(h3).split(/\n+/).map(x=>x.trim()).filter(Boolean);
    const title=(h3.match(/<title>([^<]+)/)||[])[1]||"";console.log("\n### PR TIMES "+id+"（HTTP "+s3+"）"+title.slice(0,150)+"\n```");
    let m=0;for(const l of L){if(KW.test(l)&&l.length<300){m++;if(m<=15)console.log(l)}}console.log("```");}}
 }
})();' 2>&1
echo; echo "**読むだけ。LLM 不使用（\$0）。**"
} > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
