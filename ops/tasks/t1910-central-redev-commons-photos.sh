#!/bin/bash
# **東京都心の再開発の基盤記事（tokyo-redevelopment-structure-2027）用に、足りない地区の写真を Wikimedia Commons から候補として取る（t1910・読むだけ・LLM 不使用・$0）。**
# クラウドからは Commons が 429 で読めないので Mac で取る。虎ノ門ヒルズ・麻布台ヒルズ・東京ミッドタウン日本橋・TOKYO TORCH・八重洲・浜松町の写真が記事に無い。
# 自由ライセンス（CC0 / PD / CC BY / CC BY-SA）の横長の写真を各 2 枚まで、幅 1280px で reports/t1910/ に置き、台帳 _manifest.json を残す。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; D="$RDIR/t1910"; mkdir -p "$D"
OUT="$RDIR/t1910-central-redev-commons.md"
NODE_BIN="$(command -v node 2>/dev/null || echo /usr/local/bin/node)"
UA="daily-hack-blog/1.0 (https://daily-hack.fieldbeside.com/)"
Q=("th|Toranomon%20Hills%20Station%20Tower" "az|Azabudai%20Hills" "nb|Tokyo%20Midtown%20Nihonbashi" "tt|Tokyo%20Torch%20Tokiwabashi" "ya|Yaesu%20Tokyo%20Midtown" "hm|Hamamatsucho%20World%20Trade%20Center")
: > "$D/.list.txt"; echo "[]" > "$D/_manifest.json"
for e in "${Q[@]}"; do
  k="${e%%|*}"; w="${e#*|}"
  curl -sS -m 40 -A "$UA" "https://commons.wikimedia.org/w/api.php?action=query&format=json&generator=search&gsrnamespace=6&gsrsearch=${w}%20filetype%3Abitmap&gsrlimit=30&prop=imageinfo&iiprop=url%7Csize%7Cextmetadata&iiurlwidth=1280" -o "$D/.api-$k.json"
  "$NODE_BIN" -e '
const fs=require("fs");const [D,k]=process.argv.slice(1);let j;try{j=JSON.parse(fs.readFileSync(D+"/.api-"+k+".json","utf8"))}catch(e){console.log(k+": API が読めない");process.exit(0)}
const ok=/^(CC0|Public domain|CC BY(-SA)? [0-9.]+)/i;const rows=[];
for(const p of Object.values(j.query?.pages||{})){const i=p.imageinfo?.[0];if(!i||i.width<1200||i.width<i.height)continue;const m=i.extmetadata||{};const lic=(m.LicenseShortName||{}).value||"";if(!ok.test(lic))continue;
 rows.push({file:p.title,thumb:i.thumburl,page:i.descriptionurl,w:i.width,h:i.height,lic,artist:String((m.Artist||{}).value||"").replace(/<[^>]+>/g,"").trim().slice(0,80)})}
const pick=rows.slice(0,2);pick.forEach((r,n)=>{r.key=k+(n+1)});
const mf=JSON.parse(fs.readFileSync(D+"/_manifest.json","utf8")).concat(pick);fs.writeFileSync(D+"/_manifest.json",JSON.stringify(mf,null,2));
fs.appendFileSync(D+"/.list.txt",pick.map(r=>r.key+" "+r.thumb).join("\n")+(pick.length?"\n":""));
console.log(k+": 候補 "+rows.length+" 件 / 取る "+pick.length+" 件");pick.forEach(r=>console.log("  "+r.key+" | "+r.file+" | "+r.w+"x"+r.h+" | "+r.lic+" | "+r.artist))' "$D" "$k" >> "$D/.log.txt" 2>&1
  sleep 2
done
n=0; while IFS=' ' read -r k u || [ -n "$k" ]; do [ -z "$k" ] && continue; curl -sS -m 40 -A "$UA" -o "$D/$k.jpg" "$u" && n=$((n+1)); sleep 1; done < "$D/.list.txt"
{ echo "# 都心の再開発の写真候補（$(date '+%Y-%m-%d %H:%M:%S') JST・\$0）"; echo; echo '```'; cat "$D/.log.txt"; echo "取得 $n 件"; ls -la "$D" | awk '{print $5, $9}' | grep jpg; echo '```'; echo "**読むだけ。LLM 不使用（\$0／回）。**"; } > "$OUT" 2>&1
rm -f "$D"/.api-*.json "$D/.list.txt" "$D/.log.txt"
echo "t1910 / $(basename "$OUT")"
