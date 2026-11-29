#!/bin/bash
# x560（2026-11-29・読むだけ・$0）: 利用者「ロケットナウの規約などで X とかで紹介していいかどうかは絶対確認してね」。
# 公式サイトに規約のページが無かった（x558・x559）。ヘルプセンター（rocketnow.zendesk.com）の公開の記事検索で「紹介」「招待」「規約」を探し、当たった記事の本文から SNS・禁止・転載・掲載などの文を出す。
# 何も押さない・ログインしない。LLM 不使用。
set -uo pipefail
OUT="${OPS_REPORT_DIR:-/tmp}/x560-read-rocketnow-help-referral.md"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
{
echo "# Rocket Now のヘルプセンターで紹介の決まりを探す（$(date '+%Y-%m-%d %H:%M') JST・読むだけ・\$0）"
"$NODE_BIN" -e '
const KW=/SNS|ＳＮＳ|ソーシャル|不特定|転載|公開|掲載|譲渡|売買|インターネット|ブログ|Twitter|X（|禁止|禁じ|紹介|招待|コード|リンク|不正|複数アカウント|取り消|停止/;
(async()=>{
 const base="https://rocketnow.zendesk.com/api/v2/help_center";
 const seen=new Map();
 for (const q of ["紹介","招待","友達","規約","クーポン"]) {
  for (const loc of ["ja",""]) {
   const u=base+(loc?"/"+loc:"")+"/articles/search.json?query="+encodeURIComponent(q)+"&per_page=20";
   try{ const r=await fetch(u); const j=await r.json(); console.log("検索 "+q+" ("+(loc||"全部")+"): HTTP "+r.status+" ／ "+((j.results||[]).length)+" 件");
     for(const a of (j.results||[])) if(!seen.has(a.id)) seen.set(a.id,a);
   }catch(e){console.log("検索 "+q+" 失敗 "+String(e.message).slice(0,120));}
  }
 }
 console.log("\n記事 "+seen.size+" 件");
 for (const a of seen.values()) {
  const text=String(a.body||"").replace(/<br\s*\/?>/gi,"\n").replace(/<\/(p|li|div|h\d)>/gi,"\n").replace(/<[^>]+>/g,"").replace(/&nbsp;/g," ").replace(/&amp;/g,"&");
  const lines=text.split(/\n+/).map(s=>s.trim()).filter(Boolean);
  console.log("\n## "+a.title+"\n"+a.html_url+"\n```");
  let n=0; for(const l of lines){ if(KW.test(l)){ n++; if(n<=25) console.log(l.slice(0,280)); } }
  console.log("（当たった行 "+n+" ／ 全 "+lines.length+" 行）\n```");
 }
})();' 2>&1
echo; echo "**読むだけ。公開のヘルプ記事のみ。LLM 不使用（\$0）。**"
} > "$OUT" 2>&1
head -c 300 "$OUT"
exit 0
