#!/bin/bash
# 門前仲町の再開発記事（monzen-nakacho-redevelopment-2027）に載せる X 投稿の本文・日付を、syndication で確かめる。読むだけ・LLM 不使用・$0／回・$0／日・$0／月。
# あわせて Wikimedia Commons の写真候補（門前仲町・富岡八幡宮・深川不動堂・大横川・越中島）を列挙する（クラウドは Commons が 429 で止まったため）。5 分以内。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1902-monzen-x-verify.md"
mkdir -p "$RDIR"
{
  echo "# 門前仲町の再開発記事: X 投稿の確認と Commons 候補（t1902・\$0）"
  echo ""
  echo "生成: **$(date '+%Y-%m-%dT%H:%M:%S%z')**"
  echo ""
  echo "## X 投稿（syndication で本文・日付・いいね数）"
} > "$OUT"
for ID in 1978989543131840668 2048998965161664519 2049475900111290371 2046162699944616178 1821334631649833252 1860587859343999150; do
  RES="$(curl -sS --max-time 20 "https://cdn.syndication.twimg.com/tweet-result?id=${ID}&lang=ja&token=a" 2>&1 | head -c 4000)"
  echo "$RES" | node -e '
let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{
  try{const j=JSON.parse(s);
    console.log(`- ${process.argv[1]} @${j.user&&j.user.screen_name} ${j.user&&j.user.name} 認証=${!!(j.user&&(j.user.is_blue_verified||j.user.verified))} ${j.created_at} ♥${j.favorite_count}\n  本文: ${(j.text||"").replace(/\n/g," / ")}`);
  }catch(e){console.log(`- ${process.argv[1]} 読めない: ${s.slice(0,120)}`)}
})' "$ID" >> "$OUT" 2>&1
  sleep 2
done
{
  echo ""
  echo "## Commons の写真候補（ファイル名・ライセンス・撮影者・実体 URL）"
} >> "$OUT"
for Q in "門前仲町" "富岡八幡宮" "深川不動堂" "大横川 桜" "越中島" "深川東京モダン館" "永代通り 門前仲町" "清澄通り 門前仲町"; do
  echo "" >> "$OUT"; echo "### $Q" >> "$OUT"
  curl -sS --max-time 25 -A "DailyHackBot/1.0 (https://daily-hack.fieldbeside.com)" -G "https://commons.wikimedia.org/w/api.php" \
    --data-urlencode "action=query" --data-urlencode "format=json" --data-urlencode "generator=search" \
    --data-urlencode "gsrsearch=filetype:bitmap $Q" --data-urlencode "gsrnamespace=6" --data-urlencode "gsrlimit=10" \
    --data-urlencode "prop=imageinfo" --data-urlencode "iiprop=url|size|extmetadata" --data-urlencode "iiextmetadatafilter=LicenseShortName|Artist" 2>&1 | node -e '
let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{
  try{const p=Object.values(JSON.parse(s).query.pages);
    for(const x of p){const i=x.imageinfo[0];const m=i.extmetadata||{};
      console.log(`- ${(m.LicenseShortName||{}).value} ${i.width}x${i.height} ${x.title} / ${String((m.Artist||{}).value||"").replace(/<[^>]+>/g,"").slice(0,40)} / ${i.url}`)}
  }catch(e){console.log("- 読めない: "+s.slice(0,120))}
})' >> "$OUT" 2>&1
  sleep 3
done
head -c 9000 "$OUT"
